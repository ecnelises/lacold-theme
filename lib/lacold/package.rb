# frozen_string_literal: true

require "zlib"

module Lacold
  # Small ZIP32 archives for static downloads. UTF-8, 1980-01-01, no host
  # metadata, sorted entries. The release extension still uses vsce.
  module Package
    module_function

    def zip(entries)
      local = +"".b
      central = +"".b
      entries.sort.each do |path, content|
        name = Artifacts.safe_path!(path).b
        data = content.b
        compressed = Zlib::Deflate.deflate(data, 9).byteslice(2...-4)
        header = [20, 0x800, 8, 0, 33, Zlib.crc32(data), compressed.bytesize,
                  data.bytesize, name.bytesize, 0].pack("v5V3v2")
        central << [0x02014b50, 20].pack("Vv") << header << [0, 0, 0, 0, local.bytesize].pack("v3V2") << name
        local << [0x04034b50].pack("V") << header << name << compressed
      end
      footer = [0x06054b50, 0, 0, entries.size, entries.size, central.bytesize, local.bytesize, 0].pack("Vv4V2v")
      local << central << footer
    end

    def vsix(files)
      entries = files.to_h { |file| ["extension/#{file.path.delete_prefix('vscode/')}", file.content] }
      package = JSON.parse(entries.fetch("extension/package.json"))
      package.fetch("contributes").fetch("themes").each do |ref|
        entries.fetch("extension/#{ref.fetch('path').delete_prefix('./')}")
      end
      entries["[Content_Types].xml"] = <<~XML
        <?xml version="1.0" encoding="utf-8"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
          <Default Extension="json" ContentType="application/json"/>
          <Default Extension="md" ContentType="text/markdown"/>
          <Default Extension="txt" ContentType="text/plain"/>
          <Default Extension="png" ContentType="image/png"/>
          <Default Extension="vsixmanifest" ContentType="text/xml"/>
        </Types>
      XML
      entries["extension.vsixmanifest"] = <<~XML
        <?xml version="1.0" encoding="utf-8"?>
        <PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011">
          <Metadata>
            <Identity Language="en-US" Id="#{package.fetch('name')}" Version="#{VERSION}" Publisher="#{package.fetch('publisher')}"/>
            <DisplayName>#{package.fetch('displayName')}</DisplayName>
            <Description>#{package.fetch('description')}</Description>
            <Categories>Themes</Categories>
            <Properties>
              <Property Id="Microsoft.VisualStudio.Code.Engine" Value="#{package.dig('engines', 'vscode')}"/>
              <Property Id="Microsoft.VisualStudio.Code.ExtensionKind" Value="ui,workspace,web"/>
            </Properties>
            <License>extension/LICENSE.txt</License>
          </Metadata>
          <Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation>
          <Dependencies/>
          <Assets>
            <Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/>
            <Asset Type="Microsoft.VisualStudio.Services.Content.Details" Path="extension/README.md" Addressable="true"/>
            <Asset Type="Microsoft.VisualStudio.Services.Content.License" Path="extension/LICENSE.txt" Addressable="true"/>
          </Assets>
        </PackageManifest>
      XML
      zip(entries)
    end
  end
end
