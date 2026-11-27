const response = await fetch("https://api.verifactu.com/v1/webhooks/wh_01JDV6Q4M3T9X2Y8Z7W5K1N0PB", {
  method: "DELETE",
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
  },
});
console.log(response.status);
console.log(await response.text());
