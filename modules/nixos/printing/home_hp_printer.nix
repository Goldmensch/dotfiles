{
  hardware.printers = {
    ensurePrinters = [
      {
        name = "HP_Color_LaserJet";
        location = "home";
        deviceUri = "ipp://192.168.168.35/ipp";
        model = "everywhere";
      }
    ];

    ensureDefaultPrinter = "HP_Color_LaserJet";
  };
}
