const response = await fetch("https://api.verifactu.com/v1/webhooks", {
  method: "POST",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
    "Idempotency-Key": "main-webhook",
    "Content-Type": "application/json",
  },
  body: JSON.stringify({
    url: "https://platform.example.com/webhooks/verifactu",
    events: ["record.accepted", "record.rejected", "issuer.blocked"],
  }),
});
console.log(response.status);
console.log(await response.text());
