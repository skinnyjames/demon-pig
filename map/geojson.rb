class GeoJSON < Hokusai::Block

  template <<-EOF
  [template]
    virtual
  EOF

  inject :map_control

  computed :data, default: nil
  computed :color, default: [22,22,222], convert: Hokusai::Color


  def render(canvas)
    return if data.nil?

    coords = data["geometry"]["coordinates"].map do |(lat, lng)|
      coord = Hokusai.deps.Pamphlet.LatLng.new(lat, lng)
      point = map_control.bounds.lat_lng_to_screen(coord, map_control.zoom)
      [point.x, point.y]
    end

    draw do
      polyline(coords) do |command|
        command.color = color
        command.width = 5.0
      end
    end
  end
end