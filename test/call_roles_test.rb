# frozen_string_literal: true

require_relative "test_helper"
require "rexml/document"

class CallRolesTest < Minitest::Test
  def artifact(target, theme)
    Lacold::Adapters.find(target).render([theme]).first.content
  end

  def test_all_variants_keep_a_separate_method_role
    Lacold.themes(all: true).each do |theme|
      method_color = theme.syntax.fetch(:method)
      unless theme.syntax_profile == "rainbow"
        assert_equal theme.fg, method_color
        next
      end

      assert_equal theme.spectrum[:green], theme.syntax.fetch(:function)
      assert_equal theme.spectrum[:green], theme.syntax.fetch(:definition)
      refute_equal theme.fg, theme.syntax[:function]
      refute_equal theme.fg, method_color
      refute_equal theme.syntax[:function], method_color
      red, green, blue = Lacold::Color.rgb(method_color)
      assert_operator green, :>, [red, blue].max
    end
  end

  def test_textmate_scopes_and_shared_exports
    Lacold.themes(preset: "rainbow").each do |theme|
      scopes = theme.textmate_settings.flat_map { |_, names, color, _| names.map { |s| [s, color] } }.to_h
      assert_equal theme.syntax[:method], scopes["entity.name.function.member"]
      assert_equal theme.syntax[:method], scopes["meta.member.access.python meta.function-call.generic.python"]
      assert_equal theme.syntax[:method], scopes["meta.method-call entity.name.function"]
      %w[entity.name.function entity.name.function.definition support.function meta.function-call.generic.python].each do |scope|
        assert_equal theme.spectrum[:green], scopes[scope]
      end
      refute scopes.key?("meta.function.definition entity.name.function")
      %w[bat codex].each do |target|
        xml = REXML::Document.new(artifact(target, theme))
        rule = REXML::XPath.first(xml, "//dict[string='Method calls']")
        assert_includes rule.to_s, "entity.name.function.member"
        assert_includes rule.to_s, theme.syntax[:method]
      end
    end
  end

  def test_tree_sitter_and_semantic_faces
    Lacold.themes(preset: "rainbow").each do |t|
      zed = JSON.parse(artifact("zed", t)).dig("themes", 0, "style", "syntax")
      %w[function function.call function.definition function.method.definition].each do |key|
        assert_equal t.spectrum[:green], zed.dig(key, "color")
      end
      %w[function.method function.method.call].each { |key| assert_equal t.syntax[:method], zed.dig(key, "color") }
      assert_equal "italic", zed.dig("variable.parameter", "font_style")
      vim = artifact("vim", t)
      assert_includes vim, "call s:Hi('LacoldMethod', '#{t.syntax[:method]}'"
      assert_includes vim, "@function.call Function"
      assert_includes vim, "@function.method LacoldDefinition"
      assert_includes vim, "@function.method.call LacoldMethod"
      assert_includes vim, "@lsp.type.method LacoldMethod"
      assert_includes vim, "@lsp.typemod.method.definition LacoldDefinition"
      emacs = artifact("emacs", t)
      %w[lsp-face-semhl-method tree-sitter-hl-face:method.call].each do |name|
        assert_includes emacs, %(#{name} ((t (:foreground "#{t.syntax[:method]}"))))
      end
      assert_includes emacs, %(tree-sitter-hl-face:function.call ((t (:foreground "#{t.spectrum[:green]}"))))
    end
  end

  def test_ide_calls_and_coarser_fallbacks
    Lacold.themes(preset: "rainbow").each do |t|
      xml = REXML::Document.new(artifact("intellij", t))
      %w[DEFAULT_FUNCTION_CALL DEFAULT_FUNCTION_DECLARATION METHOD_DECLARATION_ATTRIBUTES METHOD_CALL_ATTRIBUTES].each do |key|
        color = key == "METHOD_CALL_ATTRIBUTES" ? t.syntax[:method] : t.spectrum[:green]
        fg = REXML::XPath.first(xml, "//option[@name='#{key}']/value/option[@name='FOREGROUND']")
        assert_equal color.delete_prefix("#"), fg.attributes["value"].upcase
      end
      xml = REXML::Document.new(artifact("visual-studio", t))
      %w[Function FunctionTemplate MemberFunction StaticMemberFunction].each do |token|
        color = token.include?("Member") ? t.syntax[:method] : t.spectrum[:green]
        fg = REXML::XPath.first(xml, "//Color[@Name='Cpp#{token}SemanticTokenFormat']/Foreground")
        assert_equal "FF#{color.delete_prefix('#')}", fg.attributes["Source"]
      end
      assert_equal t.spectrum[:green], JSON.parse(artifact("kate", t)).dig("text-styles", "Function", "text-color")
      assert_equal t.spectrum[:green], JSON.parse(artifact("coteditor", t)).dig("commands", "color")
      assert_includes artifact("gedit", t), %(<style name="def:function" foreground="#{t.spectrum[:green]}")
    end
  end
end
