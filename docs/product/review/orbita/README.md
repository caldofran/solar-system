# Órbita en el iPad · guía de prueba

[Hito 9](https://github.com/caldofran/Whymu/milestone/9) · [Pruebas O1–O4](../../product-requirements.md#native-órbita-pilot) · [Visitas en familia](../family.md#órbita-pilot)

## Instalar con Xcode

1. Conecta el iPad al Mac, desbloquéalo y activa el modo de desarrollador. Usa una instalación de prueba con perfiles ficticios. Si ya hay datos, sigue el [protocolo de copia y recuperación](../family.md) antes de actualizar. Conserva el equipo y los identificadores al actualizar. Evita borrar la app.
2. En la raíz de la rama del piloto, con Node, Xcode y XcodeGen instalados, ejecuta los comandos de abajo.
3. En **Signing & Capabilities** selecciona el mismo equipo y la firma automática para **Whymu** y **StationWidget**. Puedes guardar el equipo en [Local.xcconfig](../../../native.md#install-on-a-physical-device). Deja la sincronización opcional apagada.
4. Selecciona el esquema **Whymu**, el iPad físico y **Run**. Pulsa **Órbita → Misiones → Experimentos**. Con texto grande, busca **Misiones** dentro de **Controles**. Comprueba también **Anatomía** y **Pasaporte** antes de entregar el iPad.

```sh
npm ci
npm run native:prepare
open Apps/iOS/Whymu.xcodeproj
```

## Primero, una vuelta para adultos

Usa el dedo, los botones o las flechas izquierda y derecha del teclado. Prueba también el puntero. Pulsa **Oír** si quieres escuchar a Pliegue. Prueba sin sonido y con VoiceOver por separado. El idioma cambia desde la cabecera. La primera columna describe tareas para una persona adulta. Deja que cada niño descubra la respuesta.

| Prueba | Qué verificar |
| --- | --- |
| [O1 · Día y noche](https://github.com/caldofran/Whymu/issues/32) | Gira desde el mediodía hasta la medianoche de la casa y vuelve atrás. El Sol se queda quieto. Cuando la casa está a oscuras, el faro está a plena luz. El reto comienza al amanecer. Avanza un cuarto de vuelta y elige el cielo de día para la casa. Comprueba y alterna los dos mediodías. |
| [O2 · Fases de la Luna](https://github.com/caldofran/Whymu/issues/33) | Empieza en cuarto creciente. Prueba las dos predicciones y omítela en otra visita. En la vista exterior la mitad que mira al Sol recibe luz. En el reto, parte de llena y prueba las cuatro posiciones. El disco tapado y VoiceOver deben guardar el secreto. Solo los dos cuartos dan medio disco brillante. |
| [O3 · Anillos de Saturno](https://github.com/caldofran/Whymu/issues/34) | Arrastra hacia abajo de una vez. Al llegar al canto, mantén el dedo apoyado y vuelve atrás sin levantarlo. Debe mantenerse la línea. Suelta, elige línea u óvalo y vuelve a bajar. En el reto, prueba la cara de la estrella antes de buscar la luna de la moneda. Comprueba desde abajo con el hueco bien abierto. |
| [O4 · Recuperación](https://github.com/caldofran/Whymu/issues/35) | Equivócate, pide dos pistas, vuelve a explorar y regresa al reto. Cambia el idioma, gira el iPad, deja la app en segundo plano y ciérrala. Vuelve a abrir la misma actividad sin conexión. Comprueba respuesta, pista y posición. El reloj y la cámara del mapa deben mantener su contexto. |
| O4 · Guardado | Resuelve sin guardar. Vuelve desde Misiones y guarda. Repite con otro resultado y comprueba que sigue habiendo una ficha original en **Pasaporte → Mis hallazgos**. Usa **Enseñar a alguien** sin que aparezca el perfil. Cambia de explorador y revisa que cada uno ve solo sus fichas. Pulsa **Guardado** y confirma si quieres quitar la ficha. La resolución se conserva. |

## Después, dos visitas breves en familia

En la primera visita pregunta «¿Qué puedes cambiar?». Deja tiempo para probar y deshacer antes de ayudar. Si se atascan, ofrece una pista y registra en privado si bastó. Al terminar pide que enseñen lo que descubrieron. Deja la segunda visita a su elección otro día.

| Modelo | Una pregunta nueva | Qué distinguir |
| --- | --- | --- |
| Casa | «Ahora eres el faro. ¿Cuándo empieza tu día?» | Girar la Tierra, mover el Sol o cambiar el reloj. |
| Luna | «¿Dónde más conseguirías medio disco?» | Mover la Luna, cambiar la orientación del iPad o explicar la fase por la sombra terrestre. |
| Saturno | «¿Puedes hacer lo mismo con una tapa?» | Cambiar el punto de vista o creer que alguien quitó los anillos. |

Para [#35](https://github.com/caldofran/Whymu/issues/35), anota por separado la revisión, versión de catálogo, iPad, iPadOS, idioma, orientación, conexión y entrada. Registra la tarea, ayuda requerida, dificultad de manejo o de comprensión, repetición voluntaria y resultado de la nueva prueba. Mantén las notas originales en privado. Omite nombres, fotos, voces y citas personales.

**Mantener** si el niño recupera el efecto y lo explica con otro ejemplo. **Revisar** la primera dificultad que se repita y volver a probarla. **Pausar** ante pérdida de datos, fallos de funcionamiento o un modelo engañoso. Las tres decisiones quedan pendientes de la prueba física y familiar.

## Registro del piloto

Esquema **Whymu**, versión 1.0.0 (1), Xcode 27.3. Cada revisión incluye las anteriores. Los códigos de catálogo son los doce primeros caracteres de SHA-256 de `Shared/Content/catalog.json`. Se pueden comprobar con `shasum -a 256 Shared/Content/catalog.json`.

| Revisión | Catálogo | Qué se comprobó en simulador |
| --- | --- | --- |
| `6c32399` | `1981c2640868` | O1 · Giro, ventanas, respuesta doble, pistas, vuelta a explorar, guardado y repetición. |
| `39e4170` | `80f2c017cdbb` | O2 · Cuatro posiciones, dos predicciones y omisión. Cortina visual y valores accesibles. Acierto con ambos cuartos. |
| `fdc4b48` | `6ed09aa093df` | O3 · Cruce con pausa, moneda, apertura por debajo y comparación de las dos caras. |
| `03a685d` | `6ed09aa093df` | O1–O4 · Revisión de gestos, flechas, accesibilidad, aislamiento, recuperación y regreso al mapa. |

La regresión completa de `fdc4b48` pasó en simuladores de iPad de 10.ª generación y iPhone 17e con el sistema 27.3. En cada dispositivo pasaron 42 pruebas unitarias y 34 de interfaz. Se omitió la prueba opcional del [atajo al vestíbulo](../README.md). Las pruebas de flechas de los experimentos se ejecutan por separado.

En `03a685d` pasaron 43 pruebas unitarias y 11 de interfaz seleccionadas en el simulador de iPad de 10.ª generación. En iPhone 17e pasaron las 43 unitarias y la recuperación entre perfiles. En iPhone 17 pasaron nueve pruebas de interfaz. También se comprobó el teclado, el mapa y la recuperación en iPad A16. Todos son simuladores con el sistema 27.3. La galería recoge las visitas en el iPad de 10.ª generación simulado. Las pruebas usan datos ficticios. Se arrastra el modelo y se pulsan botones. La exploración comienza en horizontal y en español. Se cambia al inglés y a vertical durante el reto. Las pruebas de recuperación fuerzan la alternativa local de la ISS. La red del sistema sigue disponible. El movimiento reducido se fuerza mediante un argumento de prueba en Debug.

**O4 · Recuperación.** Las pruebas usan un almacén independiente en disco. Comprueban segundo plano, cierre del proceso, reapertura del reto y del hallazgo, cambio de perfil, escritura repetida y compatibilidad con los datos anteriores. Otra prueba pausa el mapa en la Tierra y compara el astro y la hora al volver de las tres demostraciones. Confirma la posición de la cámara a mano en el dispositivo.

**iPad físico y familia.** Las tres compilaciones de desarrollo se firmaron para dispositivo. La consulta de instalación se detuvo con el iPad bloqueado. Quedan pendientes la instalación protegida, los recorridos O1–O4 en el iPad y la observación. Comprueba el arrastre con el dedo, la narración, el uso en silencio, el teclado y el puntero, VoiceOver, el tamaño del texto, el movimiento reducido y el arranque en modo avión. Registra por separado el rendimiento y cualquier problema al volver al mapa. Repite en los dos idiomas.

## Capturas del simulador

Capturas de XCUITest con exploradores ficticios. [Pruebas de visita](../../../../Apps/iOS/UITests/LessonVisitTests.swift) y [recuperación](../../../../Apps/iOS/UITests/LessonRecoveryTests.swift). Las pruebas usan el simulador de iPad de 10.ª generación con iPadOS 27.3. La carpeta incluye copias JPEG reducidas para revisión. El informe de Xcode contiene los originales.

| Día y noche | Fases de la Luna | Anillos de Saturno |
| --- | --- | --- |
| ![Globo y ventanas](earth-explore.jpg) | ![Dos vistas y predicción](moon-prediction.jpg) | ![Saturno y moneda](saturn-explore.jpg) |
| [Anochecer](earth-sunset.jpg) · [Medianoche](earth-midnight.jpg) | [Luna llena](moon-full.jpg) | [Predicción](saturn-prediction.jpg) · [Desde abajo](saturn-below.jpg) |
| [Reto](earth-challenge.jpg) · [Reintento](earth-retry.jpg) · [Pista](earth-hint.jpg) | [Reto](moon-challenge.jpg) · [Reintento](moon-retry.jpg) · [Pista](moon-hint.jpg) | [Reto](saturn-challenge.jpg) · [Reintento](saturn-retry.jpg) · [Pista](saturn-hint.jpg) |
| [Hallazgo](earth-finding.jpg) · [Guardado](earth-saved.jpg) · [Enseñar](earth-show.jpg) | [Hallazgo](moon-finding.jpg) · [Guardado](moon-saved.jpg) · [Enseñar](moon-show.jpg) | [Hallazgo](saturn-finding.jpg) · [Guardado](saturn-saved.jpg) · [Enseñar](saturn-show.jpg) |

## Modelo, contenido y procedencia

Los tres guiones [ES y EN](../../../../src/lessons.ts) tienen versión 1. La app representa demostraciones locales con tamaños exagerados. El mapa libre conserva sus posiciones calculadas. Ninguna actividad necesita la cámara, la ubicación ni un servicio web.

| Modelo | Alcance de la demostración y contraste documental |
| --- | --- |
| `solar.light.home` | [Rotación terrestre, NASA](https://science.nasa.gov/earth/facts/). Vista desde el polo norte, dos marcas opuestas en el ecuador, luz fija. Se omiten el movimiento orbital, la inclinación y el crepúsculo. Las ventanas ilustran la altura solar. |
| `solar.moon.views` | [Fases](https://science.nasa.gov/moon/moon-phases/) y [eclipses](https://science.nasa.gov/moon/eclipses/), NASA. Proyección desde el norte de la órbita con luz paralela. Se representa el disco ideal desde la dirección de la Tierra. La vista en planta omite la separación fuera del plano. No hay eclipses ni luz cenicienta. |
| `solar.rings.view` | [Saturno](https://science.nasa.gov/saturn/facts/) y [PIA01275](https://science.nasa.gov/photojournal/saturns-rings-edge-on/), NASA. La cámara cambia la proyección de bandas circulares. La moneda recorre un arco mayor para distinguir sus caras. El grosor mínimo de la línea mantiene visible el canto. El recorrido 0–100, el ajuste a 50 ±3, la observación desde 71 y la comprobación desde 82 son [reglas de interfaz](../../../design/learning.md#saturno-como-caso-de-referencia). |

Se reproyectan en memoria las [texturas de Solar System Scope](../../../../README.md#data-and-visual-credits) de Tierra y Luna, con licencia CC BY 4.0. El [vector de Pliegue](../../../design/sources.md) pertenece a Whymu y se incluye sin modificaciones. El resto del dibujo es nativo, con SwiftUI, Canvas y símbolos del sistema. Se utiliza tipografía redondeada de Apple con Dynamic Type. No se incluyen fotografías del Hubble ni datos del visor de diseño.

Revisión documental y visual interna de Codex, 1 de enero de 2027, con revisores independientes de la implementación. Quedan pendientes la revisión humana en contexto, la escucha en el dispositivo y la observación familiar.
