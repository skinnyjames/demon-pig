class GeoClue2Spec < DemonPig::Test
  let(:geo) { GeoClue2.new }

  test "geoclue works!" do
    expect(geo.latlng.class).to be(Hokusai.deps.Pamphlet.LatLng)
  end
end