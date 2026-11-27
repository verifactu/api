# >>> doc
# frozen_string_literal: true

require "digest"

module VerifactuHash
  REGISTRATION_FIELDS = %w[IDEmisorFactura NumSerieFactura FechaExpedicionFactura TipoFactura
                           CuotaTotal ImporteTotal Huella FechaHoraHusoGenRegistro].freeze
  CANCELLATION_FIELDS = %w[IDEmisorFacturaAnulada NumSerieFacturaAnulada
                           FechaExpedicionFacturaAnulada Huella FechaHoraHusoGenRegistro].freeze
  # Like String.trim() in the AEAT Java example: characters 0 to 32 (space, tab, CR, LF...)
  TRIM = /\A[\x00-\x20]+|[\x00-\x20]+\z/

  module_function

  def hash_input(names, values)
    # name=value joined with "&"; value trimmed; missing or empty -> "name="
    raise ArgumentError, "Exactly one value per field is required" if names.size != values.size

    text = names.zip(values).map { |name, value| "#{name}=#{value.to_s.gsub(TRIM, '')}" }
                .join("&").encode(Encoding::UTF_8)
    # Digest works on the raw bytes: the string must be UTF-8
    raise ArgumentError, "The string is not valid UTF-8" unless text.valid_encoding?

    text
  rescue EncodingError => e
    raise ArgumentError, "The string is not valid UTF-8 (#{e.class})"
  end

  def compute_hash(names, values)
    Digest::SHA256.hexdigest(hash_input(names, values)).upcase
  end
end
# <<< doc

if __FILE__ == $PROGRAM_NAME
  # Test against the official vectors in vectors.json (not part of the published code).
  require "json"
  vectors = JSON.parse(File.read(File.join(__dir__, "vectors.json"), encoding: "UTF-8"))["hash"]
  ok = 0
  vectors.each do |v|
    names = v["type"] == "registration" ? VerifactuHash::REGISTRATION_FIELDS : VerifactuHash::CANCELLATION_FIELDS
    h = VerifactuHash.compute_hash(names, v["fields"])
    res = h == v["expected"] ? "OK" : "FAIL"
    ok += 1 if res == "OK"
    puts "[#{res}] #{v['id']}: #{h}"
  end
  [[["89890001K"] * 7, "7 values for 8 fields"],
   [["89890001K", "\xF1".b.force_encoding("UTF-8"), "01-01-2024", "F1", "1", "1", "", "x"],
    "ISO-8859-1 value (byte F1)"]].each do |values, desc|
    VerifactuHash.hash_input(VerifactuHash::REGISTRATION_FIELDS, values)
    puts "[FAIL] guard: #{desc} does not raise"
  rescue ArgumentError
    puts "[OK] guard: #{desc} raises ArgumentError"
    ok += 1
  end
  total = vectors.size + 2
  puts "ruby hash: #{ok}/#{total}"
  exit(ok == total ? 0 : 1)
end
