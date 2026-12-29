require_relative "./map"

Hokusai::Backend.run(App) do |config|
  config.title = "DEMON PIG MAPS"
  config.width = 720 / 2.0
  config.height = 1440 / 2.0

  config.after_load do
    Hokusai.fonts.activate "Sumi/default"
  end

  # config.hot_reload = "map.rb"
end