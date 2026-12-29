module DemonPig
  class AddressSearch < Hokusai::Block
    template do
      child(Hokusai.deps.Sumi.Dropdown) do
        prop(:empty) { @results.empty? }
        prop(:format) { ->(value) { format(value) } }

        on :change do |address|
          emit("change", Hokusai.deps.Pamphlet.LatLng.new(address[:lat], address[:lng]))
        end

        on :query do |str|
          next if str.nil?

          geocode(str)
        end

        each_child(Hokusai.deps.Sumi.ListItem, :results) do |address|
          prop(:key) { address.value[:id] } 
          prop(:title) { address.value[:simple] }
          prop(:value) { address.value }
        end
      end
    end

    attr_reader :results

    def initialize(**args)
      @results = []

      super
    end

    def geocode(query)
      fetch("https://geoffrey.skinnyjames.net/api/v1/us/geocode/#{encode(query)}", { method: "GET"}) do |response|
        next unless response.code == 200

        json = response.body.json
        @results = json.map do |address|
          {
            id: address["id"],
            lat: address["latitude"],
            lng: address["longitude"],
            simple: format(address)
          }
        end
      end
    end

    def format(address)
      parts = %w[
        address_number_prefix
        address_number
        address_number_suffix
        street_premodifier
        street_predirectional
        street_pretype
        street_preseparator
        street_name
        street_posttype
        street_postdirectional
        street_postmodifier
        building
        floor
        unit
        room
        postal_community
        zip_code
        state
      ].reduce([]) do |memo, key|
        memo << address[key].to_s.upcase unless address[key].nil?
        memo
      end

      parts.join(" ")
    end
  end
end