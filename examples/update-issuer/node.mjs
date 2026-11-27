const response = await fetch("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA", {
  method: "PATCH",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
    "Content-Type": "application/json",
  },
  body: JSON.stringify({
    representation: {
      status: "registered",
      type: "direct",
      document_ref: "REP-2026-118",
      date: "2026-11-02",
    },
  }),
});
console.log(response.status);
console.log(await response.text());
