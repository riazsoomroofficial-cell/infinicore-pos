exports.getAbout = async (req, res) => {
  res.json({
    success: true,
    about: {
      software: "InfiniCore",
      version: "1.0.0",
      developer: "Mohsin Hussain Memon",
      email: "mohsinhussainmemon@gmail.com",
      phone: "03053481040",
      website: "Coming Soon",
      payment: {
        bank: "Easypaisa",
        account: "03080480883",
        jazzcash: "03003427816",
        easypaisa: "03080480883"
      },
      features: [
        "Multi-Branch POS",
        "Online Ordering",
        "QR Code Menu",
        "WhatsApp Integration",
        "Customer Display",
        "Inventory Management",
        "Excel Reports",
        "Thermal Printing",
        "Custom Software Development"
      ]
    }
  });
};