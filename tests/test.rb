module DemonPig
  module Harness
    include Theorem::Control::Harness

    load_tests do
      Dir.glob("tests/**/*_spec.rb") do |file|
        file = File.read("#{file}")
        eval file
      end

      registry
    end
  end

  module Hypothesis
    include Matchers
    include Harness
    include Theorem::Control::Hypothesis
    include Theorem::StdoutReporter
  end

  class Test
    include Hypothesis
  end
end

require_relative "../map"


DemonPig::Hypothesis.run!

