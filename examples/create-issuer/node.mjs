const response = await fetch("https://api.verifactu.com/v1/issuers", {
  method: "POST",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
    "Idempotency-Key": "issuer-customer-1042",
    "Content-Type": "application/json",
  },
  body: JSON.stringify({
    nif: "89890001K",
    legal_name: "Tienda Ejemplo SL",
    reference: "customer-1042",
    user_ref: "user-77",
    issuance_model: "own",
  }),
});
console.log(response.status);
console.log(await response.text());
