require "net/http"

uri = URI("https://api.verifactu.com/v1/webhooks/wh_01JDV6Q4M3T9X2Y8Z7W5K1N0PB/deliveries")
request = Net::HTTP::Get.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
