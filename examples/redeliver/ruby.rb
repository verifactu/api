require "net/http"

uri = URI("https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver")
request = Net::HTTP::Post.new(uri)
request["Authorization"] = "Bearer #{ENV.fetch("VERIFACTU_API_KEY")}"
request["Idempotency-Key"] = "redeliver-dlv-418"
request.body = ""
response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }
puts response.code
puts response.body
