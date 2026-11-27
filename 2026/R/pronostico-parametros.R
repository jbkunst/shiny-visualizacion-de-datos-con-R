library(forecast)

head(data.frame(pasajeros = AirPassengers))

plot(AirPassengers)

fct <- forecast(AirPassengers, h = 36, level = 90)

tail(as.data.frame(fct), 12)

plot(fct, fcol = "gold3", flwd = 3)
