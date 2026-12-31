# frozen_string_literal: true

require_relative "test_helper"

class RequestTest < Minitest::Test
  def test_cli_filters_and_rebuilds
    Dir.mktmpdir do |dir|
      build = lambda do |args|
        status = Lacold::CLI.run(["build", "--output", dir, *args], out: StringIO.new)
        assert_equal 0, status
        JSON.parse(File.read("#{dir}/manifest.json"))
      end
      full = build.call(%w[--all])
      assert_equal 108, full["variants"].size
      full["targets"].each do |target|
        assert_equal full["variants"].map { |v| v["id"] }.sort, target["aliases"].keys.sort
        assert_empty target["aliases"].values.flatten.uniq - target["files"]
      end
      default = build.call([])
      assert_equal 10, default["variants"].size
      assert_equal default["files"].keys.sort, Dir.chdir(dir) { Dir.glob("**/*").select { |f| File.file?(f) } - ["manifest.json"] }.sort
      assert_equal 5, build.call(%w[--mode light --target vim])["variants"].size
      custom = build.call(%w[--target vscode,emacs,vim --background sage --accent purple --syntax rainbow --mode light])
      assert_equal ["lacold-sage-purple-rainbow-light"], custom["variants"].map { |v| v["id"] }
      assert_equal %w[vscode emacs vim], custom["targets"].map { |t| t["id"] }
      assert_equal 54, build.call(%w[--all --mode dark --target kitty])["variants"].size
      assert_equal 1, build.call(%w[--preset paper --mode dark])["variants"].size
      assert_equal 2, build.call(%w[--color blue,blue --mode light,dark])["variants"].size
    end
  end

  def test_profiles_are_strict_and_portable
    Dir.mktmpdir do |dir|
      file = "#{dir}/profiles.json"
      config = {"background"=>"sage","accent"=>"purple","syntax"=>"rainbow","mode"=>"auto"}
      build = ->(**options) { Lacold.themes(profile:"compiler",config:file,**options) }
      File.write(file, JSON.generate(profiles:{compiler:config}))
      assert_equal %w[lacold-sage-purple-rainbow-light lacold-sage-purple-rainbow-dark], build.call.map(&:id)
      request = Lacold::Request.new({"profile"=>"compiler","config"=>file,"accent"=>"pink","mode"=>"light"})
      assert_equal ["lacold-sage-pink-rainbow-light"], request.themes.map(&:id)
      [nil, [], {"../bad"=>{}}, {"compiler"=>{"unknown"=>1}}, {"compiler"=>{"mode"=>nil}},
       {"compiler"=>{"syntax"=>"pastel"}}, {"compiler"=>{"accent"=>"../blue"}}].each do |invalid|
        File.write(file, JSON.generate(profiles:invalid))
        assert_raises(Lacold::Error) { build.call }
      end
    end
  end

  def test_invalid_and_ambiguous_arguments
    [%w[--all --preset paper], %w[--all --syntax ink], %w[--profile x], %w[--config file],
     %w[--preset air --color green], %w[--mode auto,light], %w[--target kitty,],
     %w[--background air --background sage], %w[--preset ../paper], %w[--syntax gray],
     %w[--profile p --config file --preset paper], %w[--accent rainbow]].each do |options|
      err = StringIO.new
      assert_equal 1, Lacold::CLI.run(["build", *options], err: err), options.inspect
      refute_empty err.string
    end
    %w[../outside /absolute a//b a/./b x\\y].each do |bad|
      assert_raises(Lacold::Error) { Lacold::Artifacts.safe_path!(bad) }
    end
  end

  def test_semantic_and_fallback_typography
    Lacold.themes.each do |theme|
      data = JSON.parse(Lacold::Adapters.find("vscode").render([theme]).first.content)
      semantic = data.fetch("semanticTokenColors")
      assert_equal true, semantic.dig("parameter", "italic")
      assert_equal theme.syntax[:parameter], semantic.dig("parameter", "foreground")
      assert_equal theme.syntax[:function], semantic["function"]
      assert_equal theme.syntax[:method], semantic["method"]
      assert_equal theme.syntax[:function], semantic["templateFunction"]
      %w[method.definition method.declaration templateFunction.definition templateFunction.declaration].each do |name|
        assert_equal semantic["function.declaration"], semantic.fetch(name)
      end
      assert_equal true, semantic.dig("function.declaration", "bold") if theme.bold_structure?
      parameter = data["tokenColors"].find { |entry| entry["scope"].include?("variable.parameter") }
      assert_equal "italic", parameter.dig("settings", "fontStyle")
      assert_equal theme.syntax[:parameter], parameter.dig("settings", "foreground")
    end
  end
end
