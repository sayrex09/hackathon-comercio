package pe.ayni.vecinal;

import android.Manifest;
import android.os.Build;
import androidx.core.content.ContextCompat;
import android.content.pm.PackageManager;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;
import com.google.android.gms.nearby.Nearby;
import com.google.android.gms.nearby.connection.AdvertisingOptions;
import com.google.android.gms.nearby.connection.ConnectionInfo;
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback;
import com.google.android.gms.nearby.connection.ConnectionResolution;
import com.google.android.gms.nearby.connection.ConnectionsClient;
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo;
import com.google.android.gms.nearby.connection.DiscoveryOptions;
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback;
import com.google.android.gms.nearby.connection.Payload;
import com.google.android.gms.nearby.connection.PayloadCallback;
import com.google.android.gms.nearby.connection.PayloadTransferUpdate;
import com.google.android.gms.nearby.connection.Strategy;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Puente Capacitor → Google Nearby Connections.
 *
 * Malla de SOS entre celulares SIN internet: cada teléfono anuncia y descubre a la vez (Strategy.P2P_CLUSTER, M-a-N),
 * acepta automáticamente las conexiones de otros Ayni y envía/recibe como BYTES el texto compacto "AYNI1.<base64url>".
 * La lógica de malla (dedupe, TTL, reenvío) está en la web (src/lib/red-cercana.ts); aquí solo está el transporte.
 *
 * Métodos JS: iniciar(), detener(), enviar({payload}), estado().
 * Eventos JS: "sos" {payload, de}, "estado" {activo, conectados, descubiertos}.
 */
@CapacitorPlugin(
    name = "AyniNearby",
    permissions = {
        @Permission(alias = "ubicacion", strings = { Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION }),
        @Permission(alias = "bluetooth", strings = { Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_ADVERTISE, Manifest.permission.BLUETOOTH_CONNECT }),
        @Permission(alias = "wifi", strings = { Manifest.permission.NEARBY_WIFI_DEVICES })
    }
)
public class AyniNearbyPlugin extends Plugin {
    private static final String SERVICE_ID = "pe.ayni.vecinal.sos";
    private static final String PREFIJO_NOMBRE = "ayni-";

    private final String miId = UUID.randomUUID().toString().substring(0, 8);
    private final Set<String> conectados = ConcurrentHashMap.newKeySet();
    private final Set<String> pendientes = ConcurrentHashMap.newKeySet();
    private final Set<String> descubiertos = ConcurrentHashMap.newKeySet();
    private ConnectionsClient cliente;
    private boolean activo = false;

    // ---------------------------------------------------------------- permisos

    /** Permisos de ejecución que exige cada versión de Android para Nearby. */
    private List<String> permisosNecesarios() {
        List<String> p = new ArrayList<>();
        if (Build.VERSION.SDK_INT >= 31) {
            p.add(Manifest.permission.BLUETOOTH_SCAN);
            p.add(Manifest.permission.BLUETOOTH_ADVERTISE);
            p.add(Manifest.permission.BLUETOOTH_CONNECT);
        }
        if (Build.VERSION.SDK_INT >= 33) {
            p.add(Manifest.permission.NEARBY_WIFI_DEVICES);
        }
        if (Build.VERSION.SDK_INT <= 32) {
            p.add(Manifest.permission.ACCESS_FINE_LOCATION);
        }
        return p;
    }

    private boolean tienePermisos() {
        for (String perm : permisosNecesarios()) {
            if (ContextCompat.checkSelfPermission(getContext(), perm) != PackageManager.PERMISSION_GRANTED) return false;
        }
        return true;
    }

    private String[] aliasesNecesarios() {
        List<String> a = new ArrayList<>();
        if (Build.VERSION.SDK_INT >= 31) a.add("bluetooth");
        if (Build.VERSION.SDK_INT >= 33) a.add("wifi");
        if (Build.VERSION.SDK_INT <= 32) a.add("ubicacion");
        return a.toArray(new String[0]);
    }

    // ---------------------------------------------------------------- API

    @PluginMethod
    public void iniciar(PluginCall call) {
        if (tienePermisos()) {
            arrancar(call);
        } else {
            requestPermissionForAliases(aliasesNecesarios(), call, "permisosRespondidos");
        }
    }

    @PermissionCallback
    private void permisosRespondidos(PluginCall call) {
        if (tienePermisos()) {
            arrancar(call);
        } else {
            call.reject("Faltan permisos de Bluetooth/Wi-Fi cercano para la red de SOS");
        }
    }

    private void arrancar(PluginCall call) {
        if (activo) {
            call.resolve(estadoJS());
            return;
        }
        cliente = Nearby.getConnectionsClient(getContext());
        final String nombre = PREFIJO_NOMBRE + miId;
        AdvertisingOptions adv = new AdvertisingOptions.Builder().setStrategy(Strategy.P2P_CLUSTER).build();
        DiscoveryOptions disc = new DiscoveryOptions.Builder().setStrategy(Strategy.P2P_CLUSTER).build();

        cliente.startAdvertising(nombre, SERVICE_ID, ciclo, adv)
            .addOnSuccessListener(v -> cliente.startDiscovery(SERVICE_ID, descubrimiento, disc)
                .addOnSuccessListener(v2 -> {
                    activo = true;
                    emitirEstado();
                    call.resolve(estadoJS());
                })
                .addOnFailureListener(e -> {
                    cliente.stopAdvertising();
                    call.reject("No se pudo buscar celulares cercanos: " + e.getMessage());
                }))
            .addOnFailureListener(e -> call.reject("No se pudo anunciar el celular: " + e.getMessage()));
    }

    @PluginMethod
    public void detener(PluginCall call) {
        parar();
        call.resolve(estadoJS());
    }

    @PluginMethod
    public void enviar(PluginCall call) {
        String texto = call.getString("payload");
        if (texto == null || texto.isEmpty()) {
            call.reject("payload vacío");
            return;
        }
        JSObject r = new JSObject();
        if (!activo || cliente == null || conectados.isEmpty()) {
            r.put("enviados", 0);
            call.resolve(r);
            return;
        }
        List<String> destinos = new ArrayList<>(conectados);
        cliente.sendPayload(destinos, Payload.fromBytes(texto.getBytes(StandardCharsets.UTF_8)))
            .addOnSuccessListener(v -> {
                r.put("enviados", destinos.size());
                call.resolve(r);
            })
            .addOnFailureListener(e -> call.reject("No se pudo enviar: " + e.getMessage()));
    }

    @PluginMethod
    public void estado(PluginCall call) {
        call.resolve(estadoJS());
    }

    @Override
    protected void handleOnDestroy() {
        parar();
    }

    // ---------------------------------------------------------------- Nearby

    private void parar() {
        if (cliente != null) {
            cliente.stopAdvertising();
            cliente.stopDiscovery();
            cliente.stopAllEndpoints();
        }
        activo = false;
        conectados.clear();
        pendientes.clear();
        descubiertos.clear();
        emitirEstado();
    }

    private final EndpointDiscoveryCallback descubrimiento = new EndpointDiscoveryCallback() {
        @Override
        public void onEndpointFound(String endpointId, DiscoveredEndpointInfo info) {
            String otro = info.getEndpointName();
            if (otro == null || !otro.startsWith(PREFIJO_NOMBRE)) return;
            descubiertos.add(endpointId);
            emitirEstado();
            if (conectados.contains(endpointId) || pendientes.contains(endpointId)) return;
            // ambos celulares se descubren a la vez: solo el de id menor pide la conexión (evita choques)
            if (miId.compareTo(otro.substring(PREFIJO_NOMBRE.length())) < 0) {
                pendientes.add(endpointId);
                cliente.requestConnection(PREFIJO_NOMBRE + miId, endpointId, ciclo)
                    .addOnFailureListener(e -> pendientes.remove(endpointId));
            }
        }

        @Override
        public void onEndpointLost(String endpointId) {
            descubiertos.remove(endpointId);
            pendientes.remove(endpointId);
            emitirEstado();
        }
    };

    private final ConnectionLifecycleCallback ciclo = new ConnectionLifecycleCallback() {
        @Override
        public void onConnectionInitiated(String endpointId, ConnectionInfo info) {
            // red abierta de vecinos: se acepta sin PIN (los SOS llevan CRC y se marcan "sin verificar")
            cliente.acceptConnection(endpointId, recepcion);
        }

        @Override
        public void onConnectionResult(String endpointId, ConnectionResolution resultado) {
            pendientes.remove(endpointId);
            if (resultado.getStatus().isSuccess()) {
                conectados.add(endpointId);
            }
            emitirEstado();
        }

        @Override
        public void onDisconnected(String endpointId) {
            conectados.remove(endpointId);
            pendientes.remove(endpointId);
            emitirEstado();
        }
    };

    private final PayloadCallback recepcion = new PayloadCallback() {
        @Override
        public void onPayloadReceived(String endpointId, Payload payload) {
            if (payload.getType() != Payload.Type.BYTES || payload.asBytes() == null) return;
            JSObject o = new JSObject();
            o.put("payload", new String(payload.asBytes(), StandardCharsets.UTF_8));
            o.put("de", endpointId);
            notifyListeners("sos", o);
        }

        @Override
        public void onPayloadTransferUpdate(String endpointId, PayloadTransferUpdate update) {}
    };

    private JSObject estadoJS() {
        JSObject o = new JSObject();
        o.put("activo", activo);
        o.put("conectados", conectados.size());
        o.put("descubiertos", descubiertos.size());
        return o;
    }

    private void emitirEstado() {
        notifyListeners("estado", estadoJS());
    }
}
