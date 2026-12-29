module SDBus
  class Interface
    def set(prop_name, value)
      if prop = props[prop_name]
        raise "Cannot write a readable prop" unless prop[:access] == "write" || prop[:access] == "readwrite"

        vargs = [prop[:type], value]
        args = [name, prop_name, vargs]

        conn.call(
          object.service.name,
          object.name,
          "org.freedesktop.DBus.Properties",
          "Set",
          "ssv",
          args
        )
      end
    end
  end
end

class GeoClue2
  def initialize(service = "org.freedesktop.GeoClue2")
    @service = ::SDBus.system.service(service)
  end

  def client
    @client ||= begin
      obj = @service.object("/org/freedesktop/GeoClue2/Manager")
      man = obj.interface("org.freedesktop.GeoClue2.Manager")
      path = man.call("GetClient", [{direction: "out", type: "o"}])
      cli = @service.object(path).interface("org.freedesktop.GeoClue2.Client")
      p [cli.methods]
      cli.set("DesktopId", "hokusai-pocket")
      cli.call("Start")
      # cli.on("LocationUpdated") do |old, not_old|
      #   @location = not_old
      #   p [:updated, old, not_old]
      # end
      loop do
        break if cli.get("Location") != "/"
        Hokusai.sleep 500
      end

      cli
    end
  end
  
  # Public: get latlng from GeoClue2
  #
  # Return Pamplet::LatLng
  def latlng
    loc = @service.object(client.get("Location"))
    iface = loc.interface("org.freedesktop.GeoClue2.Location")
    lat = iface.get("Latitude")
    lng = iface.get("Longitude")
    p [lat, lng]
    Hokusai.deps.Pamphlet.LatLng.new(lat, lng)
  end
end