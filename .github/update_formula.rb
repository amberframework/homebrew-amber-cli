# frozen_string_literal: true
require 'digest'

module FormulaUpdate
  def self.verified_digest(archive)
    checksum = "#{archive}.sha256"
    raise ArgumentError, "#{archive}: missing checksum" unless File.file?(checksum)
    raise ArgumentError, "#{archive}: missing archive" unless File.file?(archive)
    expected = File.binread(checksum, 512)
    pattern = /\A([0-9a-f]{64})(?: [ *]#{Regexp.escape(archive)})?\r?\n?\z/
    match = pattern.match(expected)
    raise ArgumentError, "#{archive}: malformed checksum" unless match && File.size(checksum) == expected.bytesize
    actual = Digest::SHA256.file(archive).hexdigest
    raise ArgumentError, "#{archive}: checksum mismatch" unless actual == match[1]
    actual
  end

  def self.update(file, tag)
    darwin = verified_digest('amber_cli-darwin-arm64.tar.gz')
    linux = verified_digest('amber_cli-linux-x86_64.tar.gz')
    updated = render(File.read(file), tag, darwin, linux)
    File.write(file, updated)
  end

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
  FormulaUpdate.update('Formula/amber-cli.rb', ENV.fetch('VERSION'))
end
