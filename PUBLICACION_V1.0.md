# Publicación V1.0 — inventario del paquete recibido

**Estado:** README y manifiesto incorporados a GitHub. El ZIP de distribución y sus binarios aún necesitan subirse; este manifiesto no equivale a una release publicada.

## Paquete original

- `Locura_en_la_Ciudad_v1.0.zip`: paquete completo.
- `juego/LOCURA_EN_LA_CIUDAD_v1.0.bin`: ROM NTSC, 8.192 bytes, bancos F8.
- `caratula/Locura_en_la_Ciudad.png`: carátula Atari 2600.
- `capturas/`: 23 capturas de Stella.
- `documentos/`: `Instrucciones.pdf`, `GDD_original.pdf`, `Atlas_ilustrado.pdf`, `Guia_del_banco.pdf`.
- `fuentes/`: `locura.asm`, `bank0.asm`, `bank1.asm`, `text48.asm`, `build.sh`, `tools/`, `LEEME.txt`.
- `banco_2600.zip`: banco de trabajo con herramientas y otros ejemplos.

## Verificación recomendada para la publicación

1. Comprobar estructura y CRC del ZIP con `unzip -t`.
2. Abrir la ROM en Stella y comprobar las cuatro fases y el regreso al título.
3. Compilar los fuentes con su versión de DASM y comparar SHA-256 de la ROM original con la compilada.
4. Publicar una release etiquetada `v1.0` con el ZIP íntegro y ROM independiente, y conservar carátula y documentación.

El banco es contenido de desarrollo: preservar sus licencias y documentación originales.
