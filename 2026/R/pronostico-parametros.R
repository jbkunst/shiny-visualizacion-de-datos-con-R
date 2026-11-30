library(forecast)

horizonte <- 36

nivel <- 99.99

fct <- forecast(
  serie, h = horizonte, level = nivel
)

tail(as.data.frame(fct), 12)

plot(fct, fcol = "gold3", flwd = 3)
