# frozen_string_literal: true

module Lacold
  module Adapters
    class VisualStudio < Base
      TEXT_MANAGER_CATEGORY = "{58E96763-1D3B-4E05-B6BA-FF7115FD0B7B}"
      LANGUAGE_SERVICE_CATEGORY = "{E0187991-B458-4F7E-8CA9-42C9A573B56C}"
      CLASSIFICATION_CATEGORY = "{75A05685-00A8-4DED-BAE5-E7A50BFA929A}"
      TEXT_MARKER_CATEGORY = "{FF349800-EA43-46C1-8C98-878E78F46501}"

      def id = "visual-studio"
      def name = "Visual Studio"
      def description = "Visual Studio Color Theme Designer files"

      def render(themes)
        files = themes.map { |theme| output("visual-studio/#{theme.id}.vstheme", visual_studio_theme(theme)) }
        files << target_readme
      end

      private

      def raw(color)
        "FF#{bare(color).upcase}"
      end

      def vs_color(name, foreground: nil, background: nil, transparent_foreground: false, transparent_background: false)
        values = []
        values << "<Background Type=\"CT_INVALID\" Source=\"00000000\" />" if transparent_background
        values << "<Background Type=\"CT_RAW\" Source=\"#{raw(background)}\" />" if background
        values << "<Foreground Type=\"CT_INVALID\" Source=\"00000000\" />" if transparent_foreground
        values << "<Foreground Type=\"CT_RAW\" Source=\"#{raw(foreground)}\" />" if foreground
        "      <Color Name=\"#{xml(name)}\">#{values.join}</Color>"
      end

      def visual_studio_theme(theme)
        manager_colors = [
          vs_color("Plain Text", foreground: theme.fg, background: theme.bg),
          vs_color("Selected Text", foreground: theme.fg, background: theme.selection),
          vs_color("Inactive Selected Text", foreground: theme.fg, background: theme.inactive_selection),
          vs_color("Visible Whitespace", foreground: theme.whitespace, transparent_background: true)
        ].join("\n")
        language_colors = [
          vs_color("Keyword", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("Comment", foreground: theme.muted, transparent_background: true),
          vs_color("String", foreground: theme.syntax_color(:string, theme.fg), transparent_background: true),
          vs_color("Number", foreground: theme.syntax_color(:number, theme.accent_secondary), transparent_background: true),
          vs_color("User Types", foreground: theme.syntax_color(:type, theme.accent_secondary), transparent_background: true),
          vs_color("Identifier", foreground: theme.fg, transparent_background: true),
          vs_color("Preprocessor Keyword", foreground: theme.syntax_color(:preprocessor, theme.primary), transparent_background: true),
          vs_color("Operator", foreground: theme.syntax_color(:operator, theme.secondary), transparent_background: true),
          vs_color("Line Number", foreground: theme.line_nr, transparent_background: true),
          vs_color("URL Hyperlink", foreground: theme.primary, transparent_background: true)
        ].join("\n")
        # The editor's MEF classifications are separate from language-service
        # colors. C++ uses these for control-flow keywords and directives.
        classification_colors = [
          vs_color("Keyword", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("keyword - control", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("CppControlKeywordSyntacticTokenFormat", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("C/C++ User Keywords", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("CppNewDeleteSemanticTokenFormat", foreground: theme.syntax_color(:keyword, theme.primary), transparent_background: true),
          vs_color("Preprocessor Keyword", foreground: theme.syntax_color(:preprocessor, theme.primary), transparent_background: true),
          vs_color("preprocessor text", foreground: theme.fg, transparent_background: true),
          vs_color("parameter name", foreground: theme.syntax.fetch(:parameter), transparent_background: true),
          vs_color("method name", foreground: theme.syntax.fetch(:method), transparent_background: true),
          vs_color("extension method name", foreground: theme.syntax.fetch(:method), transparent_background: true),
          vs_color("property name", foreground: theme.syntax.fetch(:property), transparent_background: true),
          vs_color("namespace name", foreground: theme.syntax.fetch(:namespace), transparent_background: true),
          vs_color("enum member name", foreground: theme.syntax.fetch(:constant), transparent_background: true),
          *%w[class struct interface enum delegate].map do |type|
            vs_color("#{type} name", foreground: theme.syntax.fetch(:type), transparent_background: true)
          end,
          vs_color("CppParameterSemanticTokenFormat", foreground: theme.syntax.fetch(:parameter), transparent_background: true),
          vs_color("CppFunctionSemanticTokenFormat", foreground: theme.syntax.fetch(:function), transparent_background: true),
          vs_color("CppFunctionTemplateSemanticTokenFormat", foreground: theme.syntax.fetch(:function), transparent_background: true),
          vs_color("CppMemberFunctionSemanticTokenFormat", foreground: theme.syntax.fetch(:method), transparent_background: true),
          vs_color("CppStaticMemberFunctionSemanticTokenFormat", foreground: theme.syntax.fetch(:method), transparent_background: true),
          vs_color("CppMemberFieldSemanticTokenFormat", foreground: theme.syntax.fetch(:property), transparent_background: true),
          vs_color("CppStaticMemberFieldSemanticTokenFormat", foreground: theme.syntax.fetch(:property), transparent_background: true),
          vs_color("CppClassTemplateSemanticTokenFormat", foreground: theme.syntax.fetch(:type), transparent_background: true),
          vs_color("CppMacroSemanticTokenFormat", foreground: theme.syntax_color(:macro, theme.accent_secondary), transparent_background: true),
          vs_color("Comment", foreground: theme.muted, transparent_background: true),
          vs_color("String", foreground: theme.syntax_color(:string, theme.fg), transparent_background: true),
          vs_color("Number", foreground: theme.syntax_color(:number, theme.accent_secondary), transparent_background: true),
          vs_color("Operator", foreground: theme.syntax_color(:operator, theme.secondary), transparent_background: true)
        ].join("\n")
        marker_colors = [
          vs_color("Current Statement", transparent_foreground: true, background: theme.line),
          vs_color("Brace Matching (Rectangle)", transparent_foreground: true, background: theme.bracket),
          vs_color("Syntax Error", foreground: theme.red, transparent_background: true),
          vs_color("Warning", foreground: theme.orange, transparent_background: true)
        ].join("\n")
        <<~XML
          <?xml version="1.0" encoding="utf-8"?>
          <Themes>
            <Theme Name="#{xml(theme.name)}" GUID="{#{stable_uuid(theme.id).upcase}}">
              <Category Name="Text Editor Text Manager Items" GUID="#{TEXT_MANAGER_CATEGORY}">
          #{manager_colors}
              </Category>
              <Category Name="Text Editor Language Service Items" GUID="#{LANGUAGE_SERVICE_CATEGORY}">
          #{language_colors}
              </Category>
              <Category Name="MEFColours" GUID="#{CLASSIFICATION_CATEGORY}">
          #{classification_colors}
              </Category>
              <Category Name="Text Editor Text Marker Items" GUID="#{TEXT_MARKER_CATEGORY}">
          #{marker_colors}
              </Category>
            </Theme>
          </Themes>
        XML
      end
    end
  end
end
