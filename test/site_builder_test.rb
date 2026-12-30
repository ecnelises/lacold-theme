# frozen_string_literal: true

require_relative "test_helper"

class SiteBuilderTest < Minitest::Test
  def test_all_downloads_and_reproducibility
    Dir.mktmpdir("lacold-site") do |directory|
      builder = Lacold::SiteBuilder.new(output_root: directory)
      builder.build
      read = ->(path) { File.binread(File.join(directory, path)) }
      data = JSON.parse(read.call("themes.json"))
      %w[index.html app.js preview.js].each { |path| assert File.file?(File.join(directory, path)) }
      assert_equal 108, data.fetch("themes").size
      assert_equal 27, data.fetch("targets").count { |target| target.fetch("status") == "available" }
      assert_equal "Codex CLI", data.fetch("targets").find { |t| t["id"] == "codex" }.fetch("name")
      keys = data["themes"].flat_map { |t| t.values_at("id", "family_id") }.uniq.sort
      data.fetch("targets").each do |target|
        index = JSON.parse(read.call(target.fetch("index")))
        assert_equal keys, index.keys.sort
        index.values.uniq.each do |path|
          assert_equal path, Lacold::Artifacts.safe_path!(path)
          assert path.start_with?("downloads/#{target['id']}/")
          assert File.size?(File.join(directory, path))
        end
        next unless target["id"] == "kitty"
        assert_equal index["lacold-air"], index["lacold-air-blue-rainbow"]
        refute_equal index["lacold-pure"], index["lacold-air-none-ink"]
      end
      snapshots = 2.times.map do |iteration|
        builder.build if iteration == 1
        Dir.glob("#{directory}/**/*").select { |file| File.file?(file) }.to_h { |file| [file, Digest::SHA256.file(file).hexdigest] }
      end
      assert_equal snapshots.first, snapshots.last
    end
  end
end
