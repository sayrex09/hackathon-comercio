package pe.ayni.vecinal;

import java.io.BufferedReader;
import java.io.FileReader;

/** Lee muestras CSV ("S,t,x,y,z" / "P,t") y escribe los eventos del detector Java ("E,t,rms,pico,duracion"). */
public class EquivalenciaDetector {
    public static void main(String[] a) throws Exception {
        DetectorSacudidas d = new DetectorSacudidas();
        StringBuilder out = new StringBuilder();
        try (BufferedReader r = new BufferedReader(new FileReader(a[0]))) {
            String l;
            while ((l = r.readLine()) != null) {
                String[] p = l.split(",");
                if (p[0].equals("N")) { d = new DetectorSacudidas(); out.append("N\n"); }
                else if (p[0].equals("P")) d.perturbar(Double.parseDouble(p[1]));
                else {
                    DetectorSacudidas.Evento e = d.push(Double.parseDouble(p[1]), Double.parseDouble(p[2]), Double.parseDouble(p[3]), Double.parseDouble(p[4]));
                    if (e != null) {
                        d.enfriar(e.t); // igual que hace la capa que consume el detector
                        out.append(String.format(java.util.Locale.ROOT, "E,%.3f,%.4f,%.4f,%.2f%n", e.t, e.rms, e.pico, e.duracion));
                    }
                }
            }
        }
        System.out.print(out);
    }
}
