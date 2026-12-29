module DemonPig
  class Pin < Hokusai::Block
    template do
      child(Hokusai::Blocks::Empty) do
        on :click do |event|
          emit("clicked", event)
        end
      end
    end

    SIZE = 36.0

    inject :map_control

    computed :marker, default: nil
    computed :color, default: [222,22,22], convert: Hokusai::Color

    def render(canvas)
      return if marker.nil?

      point = map_control.bounds.lat_lng_to_screen(marker, map_control.zoom)
      icon = Hokusai.deps.Sumi.Icons.PHOSPHOR[:map_pin]
      x = point.x - SIZE / 2.0
      y = point.y - SIZE / 2.0

      draw do
        text(icon, x, y) do |command|
          command.size = SIZE
          command.color = color
          command.font = Hokusai.fonts.get("Sumi/icons-fill")
        end
      end

      canvas.x = point.x
      canvas.y = point.y
      canvas.width = SIZE
      canvas.height = SIZE

      yield canvas
    end
  end
end