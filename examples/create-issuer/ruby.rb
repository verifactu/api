require "json"
require "net/http"

uri = URI("https://api.verifactu.com/v1/issuers")
request = Net::HTTP::Post.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
request["Idempotency-Key"] = "issuer-customer-1042"
request["Content-Type"] = "application/json"
request.body = {
  nif: "89890001K",
  legal_name: "Tienda Ejemplo SL",
  reference: "customer-1042",
  user_ref: "user-77",
  issuance_model: "own"
}.to_json
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
