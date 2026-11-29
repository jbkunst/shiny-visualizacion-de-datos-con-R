library(forecast)

head(AirPassengers)

plot(AirPassengers)

fct <- forecast(AirPassengers)

tail(as.data.frame(fct), 12)

plot(fct)
