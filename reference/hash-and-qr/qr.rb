# >>> doc
# frozen_string_literal: true

require "uri"

module QR
  BASES = {
    [true, false] => "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?",
    [true, true] => "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?",
    [false, false] => "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
    [false, true] => "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?"
  }.freeze

  module_function

  def encode_param(value)
    # Same as java.net.URLEncoder.encode(value, "UTF-8"):
    # keeps letters, digits and . - * _ ; space becomes "+"
    URI.encode_www_form_component(value.to_s.encode(Encoding::UTF_8))
  end

  def qr_url(nif, numserie, fecha, importe, verifiable: true, production: true)
    "#{BASES[[verifiable, production]]}nif=#{encode_param(nif)}&numserie=#{encode_param(numserie)}" \
      "&fecha=#{encode_param(fecha)}&importe=#{encode_param(importe)}"
  end
end
# <<< doc

if __FILE__ == $PROGRAM_NAME
  # Test against the official vectors in vectors.json (not part of the published code).
  if ARGV == ["--enc"]
    (32..126).each { |c| puts QR.encode_param(c.chr) }
    puts QR.encode_param("ñÁ€😀")
    exit 0
  end
  require "json"
  vectors = JSON.parse(File.read(File.join(__dir__, "vectors.json"), encoding: "UTF-8"))["qr"]
  ok = 0
  vectors.each do |v|
    u = QR.qr_url(*v["inputs"], verifiable: v["verifiable"], production: v["production"])
    res = u == v["expected"] ? "OK" : "FAIL"
    ok += 1 if res == "OK"
    puts "[#{res}] #{v['id']}: #{u}"
  end
  puts "ruby qr: #{ok}/#{vectors.size}"
  exit(ok == vectors.size ? 0 : 1)
end
