import type { CapacitorConfig } from "@capacitor/cli";

const config: CapacitorConfig = {
  appId: "pe.ayni.vecinal",
  appName: "Ayni",
  webDir: "out",
  android: {
    // permite hablar con un Supabase local por http en la LAN (desarrollo). En producción usa https.
    allowMixedContent: true,
  },
  server: {
    androidScheme: "https",
    cleartext: true,
  },
};

export default config;
