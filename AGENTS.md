# Edición activa

Conserva el diseño y las dimensiones de las apps existentes, incluido el ancho del sidebar. Modifica una aplicación solo en lo necesario para incorporar la funcionalidad solicitada; no aproveches el cambio para ajustar estilos, distribución, formatos u otras salidas sin petición del usuario.

Trabaja por defecto en el directorio del año más reciente disponible. Consulta ediciones anteriores como referencia solo cuando el usuario lo solicite. Limita los cambios a las presentaciones indicadas y a los recursos que utilizan.

Busca primero en los fuentes de la edición activa: archivos .qmd, R/, apps/ y estilos en assets/. Consulta los HTML generados y slides-*_files/ para comprobar el render o diagnosticar lo que ocurre en el navegador.

En secuencias de código con auto-animate, conserva visibles los números de línea desde el primer paso. Resalta las líneas que cambian y acompaña cada paso con una frase que explique su efecto en la app. Cuando el paso incorpora un bloque copiado del script, resalta el rango completo, con sus líneas vacías y su cierre. Si el primer paso recupera código de la app anterior, muéstralo numerado y sin resaltar. En los pasos siguientes usa el amarillo compartido (`#FFF2B8`) para el cambio y el mismo gris suave (`#A5AFB2`) para los números de línea, incluso cuando se atenúe el código restante.

# Contenido del curso

## Conocimientos previos del diplomado 2026

Las clases 55 y 56 de Alonso Molina preceden a las sesiones de Joshua. Da sus contenidos por aprendidos. No prepares láminas de repaso, definiciones, catálogos ni ejercicios que vuelvan a enseñarlos.

- Clase 55, *Fundamentos de visualización*: historia y principios de visualización, exploración y explicación, audiencia, narrativa y storytelling, títulos que comunican hallazgos, sesgos, arco narrativo, storyboard e IA de apoyo a la narrativa.
- Clase 56, *Visualización estadística y exploratoria*: elección de gráficos por tarea y familia, color y paletas, accesibilidad cromática, Gestalt y análisis exploratorio aplicado al clima de Chile.

Al planificar o revisar una lámina, identifica qué se aprende específicamente sobre Shiny, dashboards o reportes. Aplica los conocimientos previos dentro del caso. Por ejemplo, destaca con un acento la ruta seleccionada al cambiar un filtro o genera el titular del reporte con los datos de esa selección. La definición y los tipos de dashboard, los indicadores con referencias, el alcance de los filtros, la reactividad y los reportes parametrizados sí forman parte de estas sesiones.

Cuando el usuario pida investigar, explicar o agregar contenido didáctico, consulta primero las páginas de documentación oficial pertinentes. Si aporta una URL de documentación, léela y úsala como referencia para la explicación y los ejemplos. Verifica las firmas, los argumentos y el comportamiento de las funciones. Incluye el enlace directo cuando ayude a consultar el material.

Para Shiny, bslib y Quarto, parte de sus referencias oficiales. Para los grafos reactivos, usa también el capítulo correspondiente de Mastering Shiny.

# Estilo de las presentaciones

En las cuatro portadas, usa exactamente «Aplicaciones y visualización de datos» como `title`. Escribe el tema particular de cada clase en `subtitle` y usa ese tema en el programa.

Las cuatro portadas incluyen «Joshua Kunst · jkunst.com» debajo del tema, en una sola línea con `.cover-byline`, usando el mismo tamaño y color discretos. El sitio lleva enlace a `https://jkunst.com/`, con `target="_blank"` y `rel="noopener"`.

Las cuatro portadas comparten la composición de `assets/portada-posicion.css` y `assets/cover.js`: el bloque de texto se centra cerca del 33 % horizontal y 67 % desde arriba; el dashboard, cerca del 66 % horizontal y 34 % desde arriba. Las posiciones se ajustan a la superficie de la portada. Se conservan la tipografía y la escala originales del texto y las dimensiones originales del dashboard (790 × 716 px). Una petición de mover o posicionar estos elementos no autoriza reducirlos, agrandarlos ni cambiar sus proporciones.

Cada presentación incluye `_includes/programa.qmd` una sola vez, inmediatamente después de la portada y antes de la primera sección.

En los títulos de las apps, escribe primero «App NN», con dos dígitos. Usa solo «App NN» para la demo. Para las demás láminas usa «App NN · sección», por ejemplo «App 04 · `server`», «App 04 · `ui`», «App 04 · Repaso» y «App 05 · Reactividad». En secuencias animadas, mantén el título de sección y explica el cambio puntual bajo el código.

La numeración «App NN» queda reservada para el recorrido de pasajeros. Los títulos de las demos de tipos de dashboard son «Dashboard operacional», «Dashboard táctico», «Dashboard estratégico» y «Dashboard analítico». Los nombres `app-dash-operacional`, `app-dash-tactico`, `app-dash-estrategico` y `app-dash-analitico` se usan solo para las carpetas de `2026/apps/` y `2026/live/` y sus rutas.

Usa títulos técnicos y descriptivos. Nunca uses títulos con la fórmula «De X a Y» ni sus variantes con artículos o verbos («Del ejercicio al dashboard», «De explorar a comunicar»). Nombra directamente el tema, la tarea o el resultado. En títulos, comentarios y transiciones, describe el paso y su efecto con frases declarativas («se agrega», «se usa», «se conserva»). Nunca formules preguntas en los títulos ni en el resto de la presentación (texto, comentarios, consignas, transiciones y notas), incluso si se omiten los signos de interrogación. Usa títulos nominales como «Definición de dashboard» y frases declarativas en el desarrollo. Evita las instrucciones en segunda persona.

No asignes IDs explícitos a los encabezados de las slides (`#`, `##`, etc.): no agregues `{#id}`. Usa los identificadores automáticos que genera Quarto y actualiza enlaces, selectores y scripts al cambiar un título. Conserva las clases de estilo y los atributos funcionales de las animaciones. Registra la correspondencia entre el identificador anterior y el nuevo en `assets/slide-anchors.json` para preservar los enlaces ya publicados.

En la presentación 02 de 2026, alinea todos los títulos de las láminas a la izquierda. Centra la imagen del sidebar, no el título. No agregues separadores de sección para presentar nombres de funciones.

En el material de 2026, usa las funciones actuales de bslib para layouts. Omite las APIs anteriores y las referencias que enseñan esos layouts.

## Código y referencias

- En los repasos, compara el código con la versión anterior de la app. La anotación indica qué llamada o argumento se agrega, se reemplaza o se retira y resalta las líneas donde ocurre ese cambio.
- En la secuencia de grillas, comienza con las tres filas de `page_fillable()` y continúa con `layout_columns()`. En ambas, usa una lámina por distribución con vista grande a la izquierda, código numerado a la derecha y una frase debajo. Centra verticalmente la composición y conserva la posición del título al pasar de filas a columnas. La vista de tarjetas sustituye al visor Shinylive vacío. Anima las tarjetas entre pasos, resalta el argumento que explica el cambio y atenúa las demás líneas.
- En los demás ejemplos de layouts, usa dos láminas consecutivas: primero imagen y código lado a lado, con la imagen a la izquierda y el código a la derecha; después una demo Shinylive en vivo, con un servidor sencillo cuando haya salidas. No sustituyas la imagen por la demo en la primera lámina. Las demos pequeñas pueden definirse directamente en bloques `{shinylive-r}` del QMD.
- En la lámina de demo, explica el comportamiento del layout (colapsar un sidebar, alternar paneles, plegar secciones o distribuir el espacio). Evita describir lo obvio del ejemplo, como que un deslizador cambia un histograma. Mantén la apariencia de la demo coherente con su imagen de referencia.
- No incluyas «Ejemplo» ni «Ejemplo en vivo» en los títulos. Usa el nombre técnico de la función y, cuando haga falta, el concepto específico. El orden de componentes es sidebar, navbar, pestañas y acordeón; presenta `page_fillable()` después, al comenzar las grillas.
- En la primera lámina de cada ejemplo de layout, muestra el nombre de la función en monospace en el título y su código de uso con el contexto `ui <- ...`. Presenta primero cómo se ve y después cómo se obtiene: imagen a la izquierda y código a la derecha; para `page_navbar()`, imagen arriba y código debajo. El icono de la galería va abajo a la derecha, con espacio reservado para que no se superponga al contenido. Conserva el resaltado del bloque importante.
- Usa la misma escala tipográfica entre ejemplos: texto explicativo de 24 px, código de 20 px e interlineado 1.2, referencias al pie de 22 px; las láminas dedicadas a referencias usan el texto general de 29 px. La definición de UI mostrada debe ser la misma que ejecuta la demo y corresponder con los controles, paneles y resultados de la imagen. No sustituyas el ejemplo por otra app de pasajeros o pronósticos.
- Deja 24 px entre el texto explicativo y el código, la fila de código e imagen o la app embebida. Contempla tanto los contenedores de Quarto (`.code-copy-outer-scaffold` y `.cell`) como el `.shinylive-wrapper` que aparece al iniciar la demo; evita que sus márgenes se sumen. Recalcula el alto del visor con ese espacio incluido.
- Escribe los nombres de funciones en títulos con código inline y paréntesis, por ejemplo, `accordion()`.
- Los ejemplos breves de código y las apps embebidas deben verse completos sin barra de desplazamiento vertical (scroll Y), tanto dentro del visor o iframe como en la lámina. Dimensiona el visor según el espacio que dejan el título y el texto, y elimina márgenes sobrantes. Para código largo, divide el contenido entre láminas o pasos; para apps, usa layouts que se ajusten al espacio y paginación cuando corresponda.
- No soluciones el scroll ocultando barras, recortando contenido ni aplicando `overflow: hidden` o `overflow: clip`. Comprueba la demo con los paneles abiertos y cerrados y con los controles en sus extremos. Verifica en navegador `scrollHeight <= clientHeight + 1` en el bloque, el contenedor del visor y el documento de la app; revisa también que no haya contenido cortado. Si no hay navegador disponible, informa que la verificación visual queda pendiente.
- Evita líneas partidas automáticamente en los ejemplos breves de UI. Reduce el ejemplo o reorganiza las columnas antes de reducir la tipografía.
- En las cuatro presentaciones, aplica el mismo estilo de enlaces de contenido: color del tema y subrayado discreto de 1 px, con separación de `.15em`. Los enlaces integrados en el texto conservan su escala; los iconos, miniaturas, controles y enlaces del programa conservan su tratamiento funcional. Las reglas se definen en `2026/assets/curso.css`, sin excepciones por dominio o por presentación.
- Usa `.referencia` como bloque separado para las fuentes al pie; no apliques esa clase a un enlace dentro de un párrafo explicativo ni a una explicación sin fuente. Conserva el texto explicativo a su tamaño habitual y coloca la referencia completa en un renglón aparte. Las referencias usan 22 px, peso normal, interlineado 1.3 y el color común tenue `var(--referencia-color)`, derivado de `var(--muted)` en `2026/assets/curso.css`. Las láminas dedicadas a fuentes usan `.referencias`, con cuerpo de 29 px e interlineado 1.42.
- Las referencias al pie aparecen con el último bloque de contenido cuando la lámina tiene fragmentos; si ya acompañan un fragmento, conservan ese momento. En láminas sin incrementos permanecen visibles desde la entrada. El comportamiento común se mantiene en `2026/assets/slide-links.js`; no agregues pasos independientes solo para revelar fuentes.
- Mantén los estilos compartidos en `2026/assets/curso.css` y las reglas específicas de una composición en su archivo CSS de `assets/`. No dupliques estilos en bloques `<style>` de los QMD. Al revisar las cuatro presentaciones, compara títulos de 50 px, cuerpo y listas de 29 px, referencias de 22 px y ejemplos técnicos con su escala acordada; no cambies escalas para compensar desbordamientos.
- Usa enlaces con etiquetas descriptivas y URL directa a la documentación. Los enlaces a recursos, incluidos los generados por widgets, se abren en otra pestaña con `target="_blank"` y `rel="noopener"`. Los controles de la presentación, los pasos de código y los enlaces internos a láminas funcionan en la pestaña actual. No uses URLs desnudas, etiquetas `<small>` ni estilos basados en el dominio del enlace para formatear referencias.
- En las láminas de componentes de layouts de 2026 no añadas renglones de referencia al pie: se eliminaron completos, incluido su texto y enlace. Quitar una referencia significa quitar el renglón completo, no solo el prefijo «Referencia:».
- Mantén el texto explicativo con su tamaño habitual; aplica el estilo secundario solo a la referencia. Conserva los títulos a la izquierda y los nombres de funciones en monospace.


- En todas las apps y ejemplos, omite el argumento `resizable` de los sidebars y conserva el redimensionamiento predeterminado de bslib. No desactives el tirador lateral.

- Mantén el contador de diapositivas discreto, con un tamaño de 16 px.

- En las diapositivas dedicadas a listas, aprovecha el espacio disponible con separación bajo el título y entre ítems (40 px como punto de partida, sin sumar márgenes). No centres verticalmente todo: usa `.lista-centrada` solo cuando la composición lo justifique. Las introducciones pueden empezar arriba y distribuir el aire mediante márgenes y separación entre ítems; «La app de pasajeros» es una referencia de este tratamiento. Conserva el título arriba y alineado a la izquierda, y una escala coherente de 29 px para listas de contenido y referencias. El estilo muted no debe reducir su tamaño. Si la lista no cabe, divídela entre láminas en lugar de comprimirla o reducir la letra. Valida en navegador que no haya desbordamiento ni superposiciones.

- Usa toda la presentación `2026/slides-01.qmd` y las secciones ya revisadas de `2026/slides-02.qmd` como referencia visual para nuevas láminas y ajustes. Conserva una jerarquía tipográfica uniforme entre diapositivas equivalentes: títulos de 50 px, cuerpo y listas de 29 px; los ejemplos técnicos de layouts mantienen su escala acordada de texto de 24 px y código de 20 px. Las referencias al pie son secundarias (22 px), pero una lámina de referencias tiene cuerpo de 29 px. Mantén pesos, interlineados, márgenes y espacios entre ítems consistentes; evita excepciones locales sin una razón de contenido. Verifica el resultado servido en navegador.
- En la secuencia de pasajeros, cada versión es una app nueva. No titules las nuevas versiones como «App 03 ampliada» ni «Ampliación de la App 03». Usa «La app de pasajeros» en el recorrido y el número de la nueva app al presentar su resultado.

- En la sección de layouts, la progresión entre apps debe enseñar decisiones de distribución. La App 04 reorganiza outputs apilados mediante anidación y proporciones; la App 05 conserva los mismos outputs y explora navegación por pills para priorizar vistas. No justifiques una nueva versión solo agregando cálculos ni añadas explicaciones obvias sobre que hay múltiples distribuciones.


- En las App 04 y 05 de layouts, usa solo horizonte y nivel como controles. Mantén value boxes y gráficos con colores fijos discretos; reserva la exploración del color para la sección de temas con bslib. Conserva el selector de color de las apps anteriores donde cumple el objetivo del ejemplo básico.

- En el recorrido de cada app de la presentación 02, coloca el repaso inmediatamente después de la demo «App NN», antes de introducir otra app o pasar al grafo reactivo. Sigue el patrón de las App 02 y 03 de `slides-01.qmd`: código real con `code_block()`, resaltado por pasos y anotaciones. En los repasos de archivo completo, el código queda visible desde el inicio y el visor desplaza el bloque hasta la anotación activa al avanzar o retroceder. Las notas acompañan a su bloque; evita que aparezcan como una lista debajo del código.

- No uses negritas para enfatizar texto en las respuestas ni en el contenido de la presentación 02 de 2026. Conserva el código inline para nombres técnicos. En ajustes pequeños de texto, prioriza una edición directa sin rondas extensas de validación.

- Escribe las apps de pasajeros con la estructura habitual `ui <- page_sidebar(...)`, `server <- function(...)` y `shinyApp(ui, server)`. Define sidebar, value boxes y tarjetas directamente dentro de `ui`; no extraigas controles ni componentes a variables externas para abreviar los ejemplos. Los fragmentos didácticos pueden usar `sidebar(...)` para omitir argumentos ya explicados.

- Al recordar la reactividad en la sección de layouts, menciona `pronostico()` directamente. Puedes recordar la definición de la variable reactiva `pronostico()` al empezar la secuencia, sin añadirle etiquetas conceptuales. No uses la expresión «cálculos compartidos». Durante la construcción progresiva muestra las expresiones y outputs; al final reúne el gráfico y la tabla existentes y agrega la envoltura `server <- function(...)` antes de pasar a la UI.

- En «App 04 · `server`», el código se construye hacia abajo en una sola columna. No uses columnas CSS para repartir el código; conserva el orden vertical durante toda la animación.

- En las apps 04 y 05 conserva la tabla nativa de Shiny con `tableOutput()` y `renderTable()`, como en la App 03. Introduce DT solamente en la sección de HTMLWidgets.

- «App 04 · Repaso» muestra el archivo completo en una sola lámina con `code_block()`, resaltado por pasos y anotaciones, como «App 03 · Repaso» de slides-01. No lo separes en Interfaz, Cálculos y Salidas.

- En el recorrido de pasajeros usa «máximo» o «mes de mayor demanda prevista» en comentarios, variables y texto. La construcción de UI agrega primero los value boxes, después la tarjeta de barras y luego las grillas: indicadores y gráfico arriba; tabla y barras lado a lado debajo. La app ejecutable debe conservar esa misma estructura.

- En la conversión a HTMLWidgets muestra un solo bloque de código con UI simplificada (las tres tarjetas) y server simplificado (los tres outputs), sin envolturas. Conserva los tres visibles durante toda la secuencia: base, conversión de serie, conversión de tabla y conversión de columnas. Usa auto-animate entre estados y amarillo en las líneas de UI y server del widget que cambia. Cada cambio se acumula sobre los anteriores y lleva una explicación breve. No aísles los widgets en bloques separados ni conviertas los tres simultáneamente.

## Demos Shinylive independientes de 2026

- Todas las demos comparten el enlace del título definido mediante `data-app-url` en el encabezado. `2026/assets/slide-links.js` crea el icono SVG con la clase `.app-standalone-link`; no se agregan flechas de texto ni enlaces alternativos desde otros scripts. Para las apps con servidor R local se usa la URL del servidor en `data-app-url`, conservando el mismo título «App NN» y el mismo icono que las demos Shinylive.

- Cada demo Shinylive embebida tiene una versión independiente en `2026/live/<id-publicado>/`. En el encabezado de su lámina se usa `data-app-url="live/<id-publicado>/"`; `assets/slide-links.js` agrega junto al título el icono de ventana con flecha, con etiqueta accesible, `target="_blank"` y `rel="noopener"`. Se conserva el título y su identificador automático. El enlace se agrega a la demo, no a las láminas de código ni a los repasos.
- Las versiones independientes se generan desde `2026/` con `Rscript R/exportar-apps.R`, usando los mismos fuentes de `apps/`, sin el CSS que ajusta el visor embebido. Se exportan con `shinylive::export(..., destdir = "live", subdir = <id-publicado>)` para compartir un único runtime y los paquetes en `live/shinylive/`. Si cambia el nombre de una carpeta de `apps/`, se actualiza su correspondencia en el script para conservar la URL publicada. Al incorporar una demo, se agrega al script de exportación y se conserva su manifiesto `_shinylive-dependencies.R` cuando exista. Se comprueba que cada enlace resuelva a un `index.html`, que `app.json` incluya el código actualizado y que los recursos compartidos carguen. Si no hay navegador disponible, la revisión visual y de interacción queda pendiente.

## Flipbooks y reactividad de 2026

- En «Miremos el código» usa la extensión pública `jbkunst/quarto-flipbook`, incluida en `2026/_extensions/flipbook/`. Los dos ejemplos comparten paneles 50/50, salida «Consola», `number_lines = TRUE`, `code_size = 16`, `fig_size = c(7, 3.8)` y zoom de 115 % en el contenido. Al actualizar la extensión, comprueba los seis pasos en ambos sentidos y compara las tablas y la salida de consola con el ejemplo del curso.
- Al presentar un output, muestra la correspondencia entre los dos extremos. Por ejemplo, `tableOutput("pronosticos")` reserva el espacio en `ui` y `output$pronosticos <- renderTable({...})` registra la salida en `server`. Cada salida tiene un ID único que coincide en ambos lados.
- Usa el grafo de «App 03 · Reactividad» como referencia visual para «App 05 · Reactividad». Traza las dependencias reales de cada app y explica con un cambio de input qué se recalcula y qué resultado ve el usuario.
- La introducción a layouts reproduce la ilustración al entrar y muestra un fotograma estático con movimiento reducido. Vincula la ilustración a su contenedor para que siga funcionando si cambia el título de la sección.

## HTMLWidgets en la presentación 02 de 2026

- En la introducción, muestra la explicación a la izquierda. Al avanzar, aparece la lista de paquetes a la derecha. La lámina prescinde de los hexstickers.
- Centra verticalmente los cuatro ejemplos de widgets y los pasos de distribución de la `ui` de la App 04, incluidos los indicadores. Mantén el título arriba a la izquierda.
- En DT y Leaflet, reserva el 60 % para el resultado y el 40 % para el código. Muestra la muestra reproducible de 1.000 ventas de `modeldata::ames` en DT y reutilízala en Leaflet. Escribe un argumento por línea, también dentro de `options` o `paste()`. Comprueba a 1280 × 720 y 1600 × 900 que ninguna línea se parta automáticamente. El código mostrado y la demo usan el mismo ejemplo de `R/script-htmlwidgets.R`.
- En DT, muestra diez ventas por página y da fondo blanco y espacio inferior a la tabla y su paginación. En Leaflet, conserva la atribución del mapa base. El ejemplo usa `Esri.WorldGrayCanvas`. Si se cambia el proveedor, verifica que desde la presentación pública se vea cartografía real sin configurar credenciales: una respuesta HTTP 200 también puede contener una imagen de error.
- La tabla de funciones `*Output()` y `render*()` lleva tres líneas horizontales: arriba, bajo los encabezados y al final. En el ejemplo progresivo se parte de `library(shiny)`, `library(bslib)` y `library(forecast)`. Al introducir highcharter o DT, se resalta la nueva llamada a `library()` junto con el cambio correspondiente en `ui` y `server`.
- En «App 06 · Repaso», verifica que el bloque completo sea visible al entrar y que sus cinco anotaciones resalten el rango correspondiente.

Cuando se publique una edición para revisión, comprueba que GitHub Pages ya sirve los archivos actualizados antes de compartir los enlaces a las láminas.
