# frozen_string_literal: true

require "digest"
require "fileutils"
require "json"
require "pathname"

module Lacold
  class Builder
    attr_reader :output_root, :adapters, :themes

    def initialize(output_root:, adapters:, themes:)
      @output_root = File.expand_path(output_root)
      @adapters = adapters
      @themes = themes
    end

    def build
      FileUtils.mkdir_p(output_root)
      rendered = render_outputs
      validate_path!("manifest.json")
      prune_previous(rendered.map(&:path))
      rendered.each { |item| write(item) }
      manifest = manifest_for(rendered)
      write(Adapters::Output.new("manifest.json", "#{JSON.pretty_generate(manifest)}\n"))
      manifest
    end

    private

    def render_outputs
      seen = {}
      @aliases = {}
      adapters.flat_map do |adapter|
        files, @aliases[adapter.id] = Artifacts.render(adapter, themes)
        files.each do |item|
          validate_path!(item.path)
          if seen.key?(item.path) && seen[item.path] != item.content
            raise Error, "adapters generated conflicting content for #{item.path}"
          end
          seen[item.path] = item.content
        end
      end.uniq { |item| item.path }.sort_by(&:path)
    end

    def validate_path!(relative)
      path = output_root
      Artifacts.safe_path!(relative).split("/").each do |part|
        path = File.join(path, part)
        raise Error, "symlink in output: #{relative}" if File.symlink?(path)
      end
    end

    # Remove only unmodified outputs recorded by an earlier Lacold build.
    def prune_previous(current)
      path = File.join(output_root, "manifest.json")
      return unless File.file?(path)
      previous = JSON.parse(File.read(path))
      raise Error, "unrecognized manifest in #{output_root}" unless previous["generator_version"] && previous["files"].is_a?(Hash)
      stale = (previous["files"].keys - current).filter_map do |relative|
        validate_path!(relative)
        raise Error, "invalid target path" unless Adapters.ids.include?(relative.split("/").first)
        file = File.join(output_root, relative)
        next unless File.file?(file)
        raise Error, "modified generated file: #{relative}" unless Digest::SHA256.file(file).hexdigest == previous.dig("files", relative, "sha256")
        file
      end
      stale.each { |file| File.unlink(file) }
      stale.map { |file| File.dirname(file) }.uniq.each do |dir|
        while dir != output_root && File.directory?(dir) && Dir.empty?(dir)
          Dir.rmdir(dir)
          dir = File.dirname(dir)
        end
      end
    rescue JSON::ParserError
      raise Error, "invalid manifest in #{output_root}"
    end

    def write(item)
      destination = File.join(output_root, item.path)
      FileUtils.mkdir_p(File.dirname(destination))
      File.binwrite(destination, item.content)
    end

    def manifest_for(outputs)
      {
        "schema_version" => 2,
        "generator_version" => Lacold::VERSION,
        "backgrounds" => themes.map(&:background).uniq.sort,
        "accents" => themes.map(&:accent_name).uniq.sort,
        "syntax_profiles" => themes.map(&:syntax_profile).uniq.sort,
        "modes" => themes.map { |theme| theme.mode.to_s }.uniq.sort,
        "variants" => themes.map(&:to_h),
        "targets" => adapters.map do |adapter|
          {
            "id" => adapter.id,
            "name" => adapter.name,
            "kind" => adapter.kind,
            "aliases" => @aliases.fetch(adapter.id),
            "description" => adapter.description,
            "files" => outputs.select { |item| item.path.start_with?("#{adapter.id}/") }.map(&:path)
          }
        end,
        "files" => outputs.to_h do |item|
          [item.path, {"bytes" => item.content.bytesize, "sha256" => Digest::SHA256.hexdigest(item.content)}]
        end
      }
    end
  end
end
