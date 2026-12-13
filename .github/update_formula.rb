# frozen_string_literal: true
module FormulaUpdate
  def self.version(value)
    raise ArgumentError, 'Expected a three-part version' unless value.is_a?(String) && value.match?(/\Av?\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?\z/)
    value.sub(/\Av/,'')
  end

  def self.render(source, tag, darwin, linux)
    number = version(tag)
    raise ArgumentError, 'Expected one formula version' unless source.scan(/^  version "[^"]+"$/).length == 1
    text = source.sub(/^  version "[^"]+"$/, "  version \"#{number}\"")
    {'darwin-arm64'=>darwin, 'linux-x86_64'=>linux}.each do |target,checksum|
      raise ArgumentError, 'Expected a lowercase SHA-256' unless checksum.is_a?(String) && checksum.match?(/\A[0-9a-f]{64}\z/)
      prefix = 'https://github.com/amberframework/amber_cli/releases/download/'
      suffix = "/amber_cli-#{target}.tar.gz"
      pattern = /^( +)url "#{Regexp.escape(prefix)}[^"\/]+#{Regexp.escape(suffix)}"\n\1sha256 "[0-9a-f]{64}"$/
      raise ArgumentError, "Expected one #{target} URL and checksum" unless text.scan(pattern).length == 1
      text.sub!(pattern) do
        space = Regexp.last_match(1)
        "#{space}url \"#{prefix}v#{number}#{suffix}\"\n#{space}sha256 \"#{checksum}\""
      end
    end
    text
  end
end

if $PROGRAM_NAME == __FILE__
  file = 'Formula/amber-cli.rb'
  updated = FormulaUpdate.render(File.read(file), ENV.fetch('VERSION'), ENV.fetch('DARWIN_SHA'), ENV.fetch('LINUX_SHA'))
  File.write(file,updated)
end
