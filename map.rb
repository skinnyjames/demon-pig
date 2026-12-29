require_relative "./map/pin"
require_relative "./map/geoclue"
require_relative "./map/address_search"
require_relative "./map/geojson"

def encode(str)
  buffer = str.dup
  buffer.gsub!(/([^ a-zA-Z0-9_.\-~]+)/) do |m|
    '%' + m.unpack('H2' * m.bytesize).join('%').upcase
  end
  buffer.gsub!(' ', '%20')
  buffer
end


class App < Hokusai::Block
  template do
    child(Hokusai.deps.Sumi.Provider) do
      child(Hokusai.deps.Pamphlet.Map) do
        prop(:control) { map }
        child(Hokusai.deps.Pamphlet.TileLayer) do
          prop(:url) { "https://tile.openstreetmap.org/{z}/{x}/{y}.png" }
          prop(:headers) { headers }
        end

        child(DemonPig::AddressSearch) do
          prop(:z) { 6 }
          prop(:ztarget) { "root" }
          prop(:zposition) { Hokusai::Boundary.new(10.0, -20.0, 0.0, 10.0) }
          on :change do |latlng|
            fetch_route(latlng)
          end
        end

        child(GeoJSON) do
          prop(:z) { 23000 }
          prop(:ztarget) { "parent" }
          prop(:data) { @feature }
        end
        
        child(DemonPig::Pin) do
          prop(:z) { 4}
          prop(:marker) { @marker }
        end
      end
    end
  end

  attr_reader :map, :geoclue

  provide :geoclue, :geoclue

  def initialize(**args)
    @geoclue = GeoClue2.new
    
    center = @geoclue.latlng
    @marker = center
    @map = Hokusai.deps.Pamphlet.Control.new(@marker, zoom: 12)

    super
  end

  def headers
    {
      "User-Agent" =>  "DemonPigMaps/0.1 (+https://hokusai.skinnyjames.net; contact: zero@skinnyjames.net)"
    }
  end

  def payload(latlng)
    {
      locations: [
        {
          lat: @marker.lat,
          lon: @marker.lng,
        },
        {
          lat: latlng.lat,
          lon: latlng.lng,
        }
      ],
      costing: "auto",
      units: "miles",
      id: "demon pig routes",
      format: "json",
      shape_format: "geojson"
    }.to_json
  end
  
  def decode_polyline(junk, precision = 6)
    i = 0
    lat = 0
    lng = 0
    coordinates = []
    shift = 0
    result = 0
    byte = 0x20
    latitude_change = (10 ** precision).to_f
    longitude_change = (10 ** precision).to_f
    factor = (10 ** precision).to_f

    while i < junk.length
      byte = 0x20

      shift = 0
      result = 0
      while byte >= 0x20
        byte = junk[i].ord - 63
        
        result |= (byte & 0x1f) << shift
        shift += 5
        i += 1

      end

      lat += ((result & 1) > 0 ? ~(result >> 1) : (result >> 1))
      shift = 0
      result = 0

      byte = 0x20
      while byte >= 0x20
        byte = junk[i].ord - 63
    
        result |= (byte & 0x1f) << shift
        shift += 5
        i += 1
      end

      lng += ((result & 1) > 0 ? ~(result >> 1) : (result >> 1))

      coordinates.push([lat.to_f / factor, lng.to_f / factor])
    end

    coordinates
  end

  def fetch_route(latlng)
    @feature = nil

    json = encode(payload(latlng))
  
    fetch("https://routes.skinnyjames.net", { method: "GET"}, path: "/route?json=#{json}") do |response|
      next if response.code != 200
      @route = response.body.json
      @feature = JSON.parse({ type: "Feature", geometry: { type: "LineString", coordinates: decode_polyline(@route["trip"]["legs"][0]["shape"]) } }.to_json)
    end
  end
end



