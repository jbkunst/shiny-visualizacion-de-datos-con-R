# Adaptación de shiny-chat-patterns/R/02_ellmer_tool.R.

# 1. Conversación sin herramientas -----------------------------------------
library(ellmer)

chat <- chat_openai(
  model = "gpt-5.6-luna",
  system_prompt = paste(
    "Responde brevemente en español.",
    "No inventes datos meteorológicos actuales.",
    "Si no hay una herramienta para consultarlos, explica que no tienes acceso."
  )
)

chat$chat("Hola, conversemos brevemente.")

fecha <- format(as.Date(format(Sys.time(), tz = "UTC")) + 1, "%Y-%m-%d")
solicitud <- paste("Consulta las temperaturas y la probabilidad de lluvia en Renca, Chile, el", fecha)
chat$chat(solicitud)

# Sin una herramienta, el modelo no puede consultar el tiempo actual.

# 2. Definición y uso directo de la función --------------------------------
library(httr2)

consultar_tiempo <- function(ciudad, fecha) {
  if (length(ciudad) != 1L || is.na(ciudad) || !nzchar(trimws(ciudad))) {
    stop("La ciudad debe contener un nombre.")
  }
  dia <- tryCatch(as.Date(fecha), error = function(e) NA)
  hoy <- as.Date(format(Sys.time(), tz = "UTC", format = "%Y-%m-%d"))
  if (length(dia) != 1L || is.na(dia) || dia < hoy || dia > hoy + 15) {
    stop("La fecha debe estar entre hoy y los próximos 15 días, en UTC.")
  }

  lugares <- request("https://geocoding-api.open-meteo.com/v1/search") |>
    req_url_query(
      name = trimws(ciudad), countryCode = "CL", count = 1, language = "es"
    ) |>
    req_timeout(20) |>
    req_perform() |>
    resp_body_json()
  if (is.null(lugares$results)) stop("No se encontró la ciudad.")
  lugar <- lugares$results[[1]]

  tiempo <- request("https://api.open-meteo.com/v1/forecast") |>
    req_url_query(
      latitude = lugar$latitude,
      longitude = lugar$longitude,
      daily = paste("temperature_2m_min", "temperature_2m_max",
                    "precipitation_probability_max", sep = ","),
      timezone = "UTC", start_date = fecha, end_date = fecha
    ) |>
    req_timeout(20) |>
    req_perform() |>
    resp_body_json(simplifyVector = TRUE)
  list(
    ciudad = lugar$name, region = lugar$admin1, pais = lugar$country,
    fecha = fecha, datos = tiempo$daily, unidades = tiempo$daily_units
  )
}


# La función se ejecuta directamente en R, sin intervención del modelo.
datos_tiempo <- consultar_tiempo("Renca", fecha)
datos_tiempo$datos
datos_tiempo$unidades

# 3. Registro de la herramienta y repetición de la consulta -----------------
chat$register_tool(tool(
  consultar_tiempo,
  description = "Consulta el tiempo de una ciudad de Chile y una fecha; usa la primera coincidencia.",
  arguments = list(
    ciudad = type_string("Nombre de una ciudad de Chile."),
    fecha = type_string("Fecha AAAA-MM-DD, entre hoy y hoy + 15 días, UTC.")
  )
))

# Se repite exactamente la misma consulta en la misma conversación.
chat$chat(solicitud)
