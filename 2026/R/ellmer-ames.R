# Ejecución interactiva desde 2026/; requiere OPENAI_API_KEY en el entorno.
library(ellmer)

viviendas <- modeldata::ames
chat <- chat_openai(
  system_prompt = "Responde brevemente en español. Usa herramientas para obtener cifras de Ames."
)

resumir_viviendas <- function(precio_maximo) {
  seleccion <- viviendas[viviendas$Sale_Price <= precio_maximo, ]
  list(
    viviendas = nrow(seleccion),
    precio_mediano = if (nrow(seleccion)) median(seleccion$Sale_Price) else NULL,
    unidad = "USD nominales"
  )
}

chat$register_tool(tool(
  resumir_viviendas,
  description = "Resume las ventas hasta un precio máximo en USD.",
  arguments = list(precio_maximo = type_number("Precio máximo de venta en USD."))
))

# En la consola: chat$chat("Resume las viviendas de hasta 200000 USD.")
# En la consola: live_console(chat)
