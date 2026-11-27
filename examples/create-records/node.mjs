const response = await fetch("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records", {
  method: "POST",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
    "Idempotency-Key": "order-5531",
    "Content-Type": "application/json",
  },
  body: JSON.stringify({
    records: [
      {
        operation: "registration",
        reference: "order-5531",
        invoice_number: "A-2026-0001",
        issue_date: "2026-11-27",
        invoice_type: "F1",
        description: "Venta de material de oficina",
        recipients: [
          {
            name: "Cliente Ejemplo SL",
            nif: "89890002E",
          },
        ],
        lines: [
          {
            regime_key: "01",
            qualification: "S1",
            tax_rate: "21",
            base: "100.00",
          },
        ],
        total_tax_amount: "21.00",
        total_amount: "121.00",
      },
    ],
  }),
});
console.log(response.status);
console.log(await response.text());
