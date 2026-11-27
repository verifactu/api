const response = await fetch("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records?invoice_number=A-2026-0001", {
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
  },
});
console.log(response.status);
console.log(await response.text());
