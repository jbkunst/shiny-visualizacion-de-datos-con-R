# Chat con una herramienta de ellmer

Desde 2026 se ejecuta `shiny::runApp("apps/ames-chat-tools")`. Requiere los paquetes de
`R/preparar-sesion-04.R` y `OPENAI_API_KEY` configurada en el entorno.

La herramienta calcula el número de ventas y su precio mediano hasta un precio
máximo. La función y el cliente se crean dentro de `server`, por sesión. El chat no
modifica las vistas ni los datos originales. El ejemplo precede al dashboard con
querychat y permite identificar interfaz, cliente, herramienta y streaming.
