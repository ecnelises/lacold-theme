# frozen_string_literal: true

require "optparse"

module Lacold
  class CLI
    class << self
      def run(arguments, out: $stdout, err: $stderr)
        new(arguments, out: out, err: err).run
      rescue Error, OptionParser::ParseError, SystemCallError => error
        err.puts "lacold: #{error.message}"
        1
      end
    end

    def initialize(arguments, out:, err:)
      @arguments = arguments.dup
      @out = out
      @err = err
      @options = {output: "dist"}
    end

    def run
      command = @arguments.shift || "help"
      case command
      when "build" then build
      when "site" then site
      when "check" then check
      when "list" then list
      when "version", "--version", "-v" then @out.puts(Lacold::VERSION); 0
      when "help", "--help", "-h" then @out.puts(help); 0
      else raise Error, "unknown command: #{command}"
      end
    end

    private

    def build
      parse_common!(output: "dist", targets: true)
      themes = Request.new(@filters).themes
      adapters = selected_adapters
      manifest = Builder.new(output_root: @options[:output], adapters: adapters, themes: themes).build
      @out.puts "Generated #{manifest.fetch('files').size} files for #{themes.size} themes in #{@options[:output]}"
      0
    end

    def site
      parse_common!(output: "_site", targets: false)
      themes = Lacold.themes(all: true)
      SiteBuilder.new(output_root: @options[:output], themes: themes).build
      @out.puts "Built Lacold Composer in #{@options[:output]}"
      0
    end

    def check
      raise OptionParser::InvalidOption, @arguments.join(" ") unless @arguments.empty?
      Validator.new.validate!
      @out.puts "Validated #{Lacold.themes.size} presets/modes, #{Catalog::ALL.size * 2} combinations and #{Adapters.all.size} targets"
      0
    end

    def list
      raise OptionParser::InvalidOption, @arguments.join(" ") unless @arguments.empty?
      @out.puts Catalog.describe
      @out.puts "Default build: 10 variants. --all: 108 variants. Adaptive targets combine pairs."
      @out.puts "Targets: #{Adapters.ids.join(', ')}"
      0
    end

    def parse_common!(output:, targets:)
      @options[:output] = output
      @filters = {}
      parser = OptionParser.new do |options|
        options.on("-o", "--output DIRECTORY") do |value|
          raise Error, "empty output directory" if value.strip.empty?
          @options[:output] = value
        end
        if targets
          Request.options(options, @filters)
          options.on("--all") { @filters["all"] = true }
          options.on("--target NAMES") do |value|
            raise Error, "duplicate --target" if @options[:targets]
            @options[:targets] = Request.csv(value)
          end
        end
      end
      parser.parse!(@arguments)
      raise OptionParser::InvalidOption, @arguments.join(" ") unless @arguments.empty?
    end

    def selected_adapters
      return Adapters.all unless @options[:targets]

      @options[:targets].map { |target| Adapters.find(target) }.uniq
    end

    def help
      <<~HELP
        Lacold #{Lacold::VERSION} — generate restrained ink-first themes

        Usage:
          bin/lacold list
          bin/lacold build [--preset NAME | --profile NAME --config FILE]
                           [--background NAME] [--accent NAME] [--syntax NAME]
                           [--mode NAMES] [--target NAMES] [--output DIR]
          bin/lacold build [--all | --color NAMES] [--mode NAMES] [--target NAMES] [--output DIR]
          bin/lacold site [--output DIR]
          bin/lacold check
          bin/lacold version

        #{Catalog.describe.strip}
        Default: five preset pairs. --all builds 54 pairs. NAMES accepts comma lists.
        For managed installs, source lacold.fish, lacold.bash or lacold.zsh and run lacold help.
      HELP
    end
  end
end
