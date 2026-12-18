# ML Kit (reconocimiento facial, RostroCanal.kt; códigos QR, MensajesCanal.kt) crea sus registros de
# componentes por reflexión con el constructor sin argumentos. R8 en modo
# completo (AGP 9) lo elimina y en release ML Kit no se inicia
# («Could not instantiate ...FaceRegistrar: NoSuchMethodException <init>»).
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    <init>();
}
