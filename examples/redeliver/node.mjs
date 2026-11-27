const response = await fetch("https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver", {
  method: "POST",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
    "Idempotency-Key": "redeliver-dlv-418",
  },
});
console.log(response.status);
console.log(await response.text());
