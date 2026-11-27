# >>> doc
require "openssl"

# header: Verifactu-Signature; body: the raw request body, exactly as received (request.raw_post or similar)
def signature_valid?(secret, header, body, now = Time.now.to_i)
  parts = header.split(",").to_h { |p| p.split("=", 2) }
  t = parts["t"].to_s
  return false unless t.match?(/\A\d+\z/) && (now - t.to_i).abs <= 300

  expected = OpenSSL::HMAC.hexdigest("SHA256", secret, "#{t}.#{body}")
  OpenSSL.secure_compare(expected, parts["v1"].to_s)
end
# <<< doc

s, h, b, t = ENV.values_at("WEBHOOK_SECRET", "SIGNATURE_HEADER", "WEBHOOK_BODY", "NOW")
t = t.to_i
puts "valid=#{signature_valid?(s, h, b, t)} tampered=#{signature_valid?(s, h, "#{b} ", t)} expired=#{signature_valid?(s, h, b, t + 301)}"
