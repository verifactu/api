require "net/http"

uri = URI("https://api.verifactu.com/v1/records/rec_01JDV7A2B3C4D5E6F7G8H9J0KA")
request = Net::HTTP::Get.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
