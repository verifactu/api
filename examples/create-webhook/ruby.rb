require "json"
require "net/http"

uri = URI("https://api.verifactu.com/v1/webhooks")
request = Net::HTTP::Post.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
request["Idempotency-Key"] = "main-webhook"
request["Content-Type"] = "application/json"
request.body = {
  url: "https://platform.example.com/webhooks/verifactu",
  events: ["record.accepted", "record.rejected", "issuer.blocked"]
}.to_json
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
