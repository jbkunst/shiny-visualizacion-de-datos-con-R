# Edición activa

Trabaja por defecto en el directorio del año más reciente disponible. Consulta ediciones anteriores como referencia solo cuando el usuario lo solicite. Limita los cambios a las presentaciones indicadas y a los recursos que utilizan.

Busca primero en los fuentes de la edición activa: archivos .qmd, R/, apps/ y estilos en assets/. Consulta los HTML generados y slides-*_files/ para comprobar el render o diagnosticar lo que ocurre en el navegador.

En secuencias de código con auto-animate, conserva visibles los números de línea desde el primer paso. Resalta las líneas que cambian y acompaña cada paso con una frase que explique su efecto en la app. Cuando el paso incorpora un bloque copiado del script, resalta el rango completo, con sus líneas vacías y su cierre. Usa el mismo gris suave en todos los números de línea.

# Contenido del curso

Cuando el usuario pida investigar, explicar o agregar contenido didáctico, consulta primero las páginas de documentación oficial pertinentes. Si aporta una URL de documentación, léela y úsala como referencia para la explicación y los ejemplos. Verifica las firmas, los argumentos y el comportamiento de las funciones. Incluye el enlace directo cuando ayude a consultar el material.

Para Shiny, bslib y Quarto, parte de sus referencias oficiales. Para los grafos reactivos, usa también el capítulo correspondiente de Mastering Shiny.

# Estilo de las presentaciones

En los títulos de las apps, escribe primero «App NN», con dos dígitos. Usa solo «App NN» para la demo. Para las demás láminas usa «App NN · sección», por ejemplo «App 04 · `server`», «App 04 · `ui`», «App 04 · Repaso» y «App 05 · Reactividad». En secuencias animadas, mantén el título de sección y explica el cambio puntual bajo el código.

En los ejemplos de DT y Leaflet, escribe un argumento por línea y ajusta el ancho de las columnas para que el código, incluidas las rutas literales, quepa sin saltos automáticos.

Usa títulos técnicos y descriptivos. En títulos, comentarios y transiciones, describe el paso y su efecto con frases declarativas («se agrega», «se usa», «se conserva»). Evita las preguntas didácticas y las instrucciones en segunda persona.

No asignes IDs explícitos a los encabezados de las slides (`#`, `##`, etc.): no agregues `{#id}`. Usa los identificadores automáticos que genera Quarto y actualiza enlaces, selectores y scripts al cambiar un título. Conserva las clases de estilo y los atributos funcionales de las animaciones.

En la presentación 02 de 2026, alinea todos los títulos de las láminas a la izquierda. Centra la imagen del sidebar, no el título. No agregues separadores de sección para presentar nombres de funciones.

En el material de 2026, usa las funciones actuales de bslib para layouts. Omite las APIs anteriores y las referencias que enseñan esos layouts.

## Código y referencias

- En la secuencia de grillas, comienza con las tres filas de `page_fillable()` y continúa con `layout_columns()`. En ambas, usa una lámina por distribución con vista grande a la izquierda, código numerado a la derecha y una frase debajo. Anima las tarjetas entre pasos, resalta el argumento que explica el cambio y atenúa las demás líneas.
- En los demás ejemplos de layouts, usa dos láminas consecutivas: primero imagen y código lado a lado, con la imagen a la izquierda y el código a la derecha; después una demo Shinylive en vivo, con un servidor sencillo cuando haya salidas. No sustituyas la imagen por la demo en la primera lámina. Las demos pequeñas pueden definirse directamente en bloques `{shinylive-r}` del QMD.
- En la lámina de demo, explica el comportamiento del layout (colapsar un sidebar, alternar paneles, plegar secciones o distribuir el espacio). Evita describir lo obvio del ejemplo, como que un deslizador cambia un histograma. Mantén la apariencia de la demo coherente con su imagen de referencia.
- No incluyas «Ejemplo» ni «Ejemplo en vivo» en los títulos. Usa el nombre técnico de la función y, cuando haga falta, el concepto específico. El orden de componentes es sidebar, navbar, pestañas y acordeón; presenta `page_fillable()` después, al comenzar las grillas.
- En la primera lámina de cada ejemplo de layout, muestra el nombre de la función en monospace en el título y su código de uso con el contexto `ui <- ...`. Presenta primero cómo se ve y después cómo se obtiene: imagen a la izquierda y código a la derecha; para `page_navbar()`, imagen arriba y código debajo. El icono de la galería va abajo a la derecha, con espacio reservado para que no se superponga al contenido. Conserva el resaltado del bloque importante.
- Usa la misma escala tipográfica entre ejemplos: texto explicativo de 24 px, código de 20 px e interlineado 1.2, referencias al pie de 22 px; las láminas dedicadas a referencias usan el texto general de 29 px. La definición de UI mostrada debe ser la misma que ejecuta la demo y corresponder con los controles, paneles y resultados de la imagen. No sustituyas el ejemplo por otra app de pasajeros o pronósticos.
- Deja 24 px entre el texto explicativo y el código, la fila de código e imagen o la app embebida. Contempla tanto los contenedores de Quarto (`.code-copy-outer-scaffold` y `.cell`) como el `.shinylive-wrapper` que aparece al iniciar la demo; evita que sus márgenes se sumen. Recalcula el alto del visor con ese espacio incluido.
- Escribe los nombres de funciones en títulos con código inline y paréntesis, por ejemplo, `accordion()`.
- Todos los bloques de código y las apps embebidas deben verse completos sin barra de desplazamiento vertical (scroll Y), tanto dentro del visor o iframe como en la lámina. Dimensiona el visor según el espacio que dejan el título y el texto, y elimina márgenes sobrantes. Para código largo, divide el contenido entre láminas o pasos; para apps, usa layouts que se ajusten al espacio y paginación cuando corresponda.
- No soluciones el scroll ocultando barras, recortando contenido ni aplicando `overflow: hidden` o `overflow: clip`. Comprueba la demo con los paneles abiertos y cerrados y con los controles en sus extremos. Verifica en navegador `scrollHeight <= clientHeight + 1` en el bloque, el contenedor del visor y el documento de la app; revisa también que no haya contenido cortado. Si no hay navegador disponible, informa que la verificación visual queda pendiente.
- Evita líneas partidas automáticamente en los ejemplos breves de UI. Reduce el ejemplo o reorganiza las columnas antes de reducir la tipografía.
- Usa la clase `.referencia` para enlaces o bloques de referencias y `.referencias` para una lámina dedicada a fuentes. El estilo común está en `2026/assets/curso.css`: texto muted (`var(--muted)`). Las referencias al pie usan 22 px, peso normal e interlineado 1.3; una lámina dedicada a fuentes usa la misma escala que el contenido general: 29 px e interlineado 1.42.
- Usa enlaces con etiquetas descriptivas y URL directa a la documentación. No uses URLs desnudas, etiquetas `<small>` ni estilos basados en el dominio del enlace para formatear referencias.
- En las láminas de componentes de layouts de 2026 no añadas renglones de referencia al pie: se eliminaron completos, incluido su texto y enlace. Quitar una referencia significa quitar el renglón completo, no solo el prefijo «Referencia:».
- Mantén el texto explicativo con su tamaño habitual; aplica el estilo secundario solo a la referencia. Conserva los títulos a la izquierda y los nombres de funciones en monospace.


- En las demos de layouts, usa `sidebar(resizable = FALSE, ...)` para evitar el tirador lateral que puede confundirse con una barra de scroll.

- Mantén el contador de diapositivas discreto, con un tamaño de 16 px.

- En las diapositivas dedicadas a listas, aprovecha el espacio disponible con separación bajo el título y entre ítems (40 px como punto de partida, sin sumar márgenes). No centres verticalmente todo: usa `.lista-centrada` solo cuando la composición lo justifique. Las introducciones pueden empezar arriba y distribuir el aire mediante márgenes y separación entre ítems; «La app de pasajeros» es una referencia de este tratamiento. Conserva el título arriba y alineado a la izquierda, y una escala coherente de 29 px para listas de contenido y referencias. El estilo muted no debe reducir su tamaño. Si la lista no cabe, divídela entre láminas en lugar de comprimirla o reducir la letra. Valida en navegador que no haya desbordamiento ni superposiciones.

- Usa toda la presentación `2026/slides-01.qmd` y las secciones ya revisadas de `2026/slides-02.qmd` como referencia visual para nuevas láminas y ajustes. Conserva una jerarquía tipográfica uniforme entre diapositivas equivalentes: títulos de 50 px, cuerpo y listas de 29 px; los ejemplos técnicos de layouts mantienen su escala acordada de texto de 24 px y código de 20 px. Las referencias al pie son secundarias (22 px), pero una lámina de referencias tiene cuerpo de 29 px. Mantén pesos, interlineados, márgenes y espacios entre ítems consistentes; evita excepciones locales sin una razón de contenido. Verifica el resultado servido en navegador.
- En la secuencia de pasajeros, cada versión es una app nueva. No titules las nuevas versiones como «App 03 ampliada» ni «Ampliación de la App 03». Usa «La app de pasajeros» en el recorrido y el número de la nueva app al presentar su resultado.

- En la sección de layouts, la progresión entre apps debe enseñar decisiones de distribución. La App 04 reorganiza outputs apilados mediante anidación y proporciones; la App 05 conserva los mismos outputs y explora navegación por pills para priorizar vistas. No justifiques una nueva versión solo agregando cálculos ni añadas explicaciones obvias sobre que hay múltiples distribuciones.


- En las App 04 y 05 de layouts, usa solo horizonte y nivel como controles. Mantén value boxes y gráficos con colores fijos discretos; reserva la exploración del color para la sección de temas con bslib. Conserva el selector de color de las apps anteriores donde cumple el objetivo del ejemplo básico.

- En el recorrido de cada app de la presentación 02, coloca el repaso inmediatamente después de la demo «App NN», antes de introducir otra app o pasar al grafo reactivo. Sigue el patrón de las App 02 y 03 de `slides-01.qmd`: código real con `code_block()`, resaltado por pasos y anotaciones. Si el archivo es largo, divide el repaso en láminas consecutivas legibles, sin scroll, manteniendo esa secuencia.

- No uses negritas para enfatizar texto en las respuestas ni en el contenido de la presentación 02 de 2026. Conserva el código inline para nombres técnicos. En ajustes pequeños de texto, prioriza una edición directa sin rondas extensas de validación.

- Escribe las apps de pasajeros con la estructura habitual `ui <- page_sidebar(...)`, `server <- function(...)` y `shinyApp(ui, server)`. Define sidebar, value boxes y tarjetas directamente dentro de `ui`; no extraigas controles ni componentes a variables externas para abreviar los ejemplos. Los fragmentos didácticos pueden usar `sidebar(...)` para omitir argumentos ya explicados.

- Al recordar la reactividad en la sección de layouts, menciona `pronostico()` directamente. Puedes recordar la definición de la variable reactiva `pronostico()` al empezar la secuencia, sin añadirle etiquetas conceptuales. Durante la construcción progresiva muestra las expresiones y outputs; al final reúne el gráfico y la tabla existentes y agrega la envoltura `server <- function(...)` antes de pasar a la UI.

- En «App 04 · `server`», el código se construye hacia abajo en una sola columna. No uses columnas CSS para repartir el código; conserva el orden vertical durante toda la animación.

- En las apps 04 y 05 conserva la tabla nativa de Shiny con `tableOutput()` y `renderTable()`, como en la App 03. Introduce DT solamente en la sección de HTMLWidgets.

- «App 04 · Repaso» muestra el archivo completo en una sola lámina con `code_block()`, resaltado por pasos y anotaciones, como «App 03 · Repaso» de slides-01. No lo separes en Interfaz, Cálculos y Salidas.

- En el recorrido de pasajeros usa «máximo» o «mes de mayor demanda prevista» en comentarios, variables y texto. La construcción de UI agrega primero los value boxes, después la tarjeta de barras y luego las grillas: indicadores y gráfico arriba; tabla y barras lado a lado debajo. La app ejecutable debe conservar esa misma estructura.

- En la conversión a HTMLWidgets muestra un solo bloque de código con UI simplificada (las tres tarjetas) y server simplificado (los tres outputs), sin envolturas. Conserva los tres visibles durante toda la secuencia: base, conversión de serie, conversión de tabla y conversión de columnas. Usa auto-animate entre estados y amarillo en las líneas de UI y server del widget que cambia. Cada cambio se acumula sobre los anteriores y lleva una explicación breve. No aísles los widgets en bloques separados ni conviertas los tres simultáneamente.
