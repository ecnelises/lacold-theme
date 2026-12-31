# frozen_string_literal: true

require "fileutils"
require "json"
require_relative "package"

module Lacold
  class SiteBuilder
    REPOSITORY = "https://github.com/ecnelises/lacold-theme"
    attr_reader :output_root, :themes

    def initialize(output_root:, themes: Lacold.themes(all: true))
      @output_root = File.expand_path(output_root)
      @themes = themes
    end

    def build
      source = File.expand_path("../../site", __dir__)
      FileUtils.mkdir_p(output_root)
      # Aozy serves JS and CSS with long cache lifetimes. Version both the
      # entry point and its module imports whenever a source file changes.
      assets = Dir.children(source).sort.to_h { |name| [name, File.binread(File.join(source, name))] }
      digest = Digest::SHA256.hexdigest(VERSION + assets.values.join)[0, 16]
      assets.each do |name, bytes|
        write(name, bytes.gsub(/(app\.js|styles\.css|preview\.js|themes\.json)(?=")/) { |file| "#{file}?v=#{digest}" })
      end
      write("wordmark.png", File.binread(File.join(source, "../assets/lacold-wordmark-logo.png")))
      data = {
        "version" => VERSION, "repository" => REPOSITORY,
        "presets" => Catalog::PRESETS.keys, "backgrounds" => Catalog::BACKGROUNDS,
        "accents" => Catalog::ACCENTS, "profiles" => Catalog::SYNTAX,
        "themes" => themes.map(&:to_h), "targets" => Adapters.all.map { |adapter| build_target(adapter) }
      }
      write("themes.json", JSON.generate(data))
      data
    end

    private

    def write(relative, content)
      path = output_root
      Artifacts.safe_path!(relative).split("/").each do |part|
        path = File.join(path, part)
        raise Error, "symlink in site: #{relative}" if File.symlink?(path)
      end
      FileUtils.mkdir_p(File.dirname(path))
      File.binwrite(path, content)
    end

    def build_target(adapter)
      id = adapter.id
      cache = {}
      index = {}
      themes.group_by(&:family_id).each do |family, variants|
        sets = variants.map { |theme| [theme.id, [theme]] }
        sets << [family, variants] if variants.size == 2
        sets.each do |key, group|
          chosen = group.map { |theme| Artifacts.representative(id, theme) }
          name = chosen.size == 1 ? chosen.first.id : chosen.first.family_id
          name = "terminal" if id == "agy"
          index[key] = cache[name] ||= download(adapter, name, chosen)
        end
      end
      path = "downloads/#{id}/index.json"
      write(path, JSON.generate(index))
      readme = File.read(File.expand_path("../../targets/#{id}/README.md", __dir__))
      {
        "id" => id, "name" => adapter.name, "status" => "available", "kind" => adapter.kind,
        "description" => adapter.description, "index" => path,
        "syntax" => !Artifacts::NO_SYNTAX.include?(id), "adaptive" => Artifacts::ADAPTIVE.include?(id),
        "install" => readme.split(/\n\n/)[1].gsub(/[`*]/, "").gsub(/\s+/, " ").strip
      }
    end

    def download(adapter, key, group)
      files = adapter.render(group)
      native = files.reject { |file| file.path.end_with?("/README.md") }
      directory = "downloads/#{adapter.id}"
      if adapter.id == "vscode"
        path = "#{directory}/#{key}.vsix"
        content = Package.vsix(files)
      elsif native.one? && adapter.id != "dr-racket"
        path = "#{directory}/#{File.basename(native.first.path)}"
        content = native.first.content
      else
        path = "#{directory}/#{key}.zip"
        content = Package.zip(files.to_h { |file| [file.path, file.content] })
      end
      write(path, content)
      path
    end
  end
end
