require "json"
require "net/http"

uri = URI("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA")
request = Net::HTTP::Patch.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
request["Content-Type"] = "application/json"
request.body = {
  representation: {
    status: "registered",
    type: "direct",
    document_ref: "REP-2026-118",
    date: "2026-11-02"
  }
}.to_json
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
