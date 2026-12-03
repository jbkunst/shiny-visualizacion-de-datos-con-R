# Ejercicio 01 · Portal inmobiliario con Ames

Se construye un buscador de viviendas con `modeldata::ames`, inspirado en las funciones de Portal Inmobiliario. Las ventas históricas simulan el catálogo de propiedades disponibles. La app inicial se ejecuta desde `2026/` con `shiny::runApp("apps/ames-ejercicio-01")`.

La búsqueda filtra por rango de precios y por presencia o ausencia de garaje y chimenea. «Todos» omite el filtro correspondiente; el rango incluye ambos extremos. El barrio se conserva como información de cada vivienda.

Una tabla presenta las viviendas filtradas y un mapa Leaflet ubica esos mismos resultados. Ambos leen `seleccion()` y se actualizan juntos al cambiar los filtros. Cada marcador muestra precio, barrio y características.

La app inicial reserva espacio para ambas vistas. Los filtros y el mapa quedan por completar. Las cuatro ayudas muestran selección y renombrado de campos, rango de precios, condiciones de garaje y chimenea, y ubicación en el mapa.
