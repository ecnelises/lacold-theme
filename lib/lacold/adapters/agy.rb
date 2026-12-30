# frozen_string_literal: true

module Lacold
  module Adapters
    class Agy < Base
      def id = "agy"
      def name = "Agy"
      def kind = "integration"
      def description = "Antigravity CLI terminal-color integration"

      def render(_themes)
        [output("agy/terminal.json", json({"colorScheme" => "terminal"})), target_readme]
      end
    end
  end
end
