require "net/http"

uri = URI("https://api.verifactu.com/v1/issuers?nif=89890001K")
request = Net::HTTP::Get.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
