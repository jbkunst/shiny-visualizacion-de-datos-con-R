library(forecast)

url <- paste0(
  "https://jkunst.com/",
  "shiny-visualizacion-de-datos-con-R/",
  "2026/datos/passengers.csv"
)
pasajeros <- read.csv(url)
head(pasajeros, 3)

serie <- ts(
  pasajeros$internacional,
  start = c(2010, 1),
  frequency = 12
)
plot(serie)

fct <- forecast(serie)

tail(as.data.frame(fct), 12)

plot(fct)
