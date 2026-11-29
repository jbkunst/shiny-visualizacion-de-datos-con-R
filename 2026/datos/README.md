`paises-mapa.csv` conserva las filas y variables de `apps/02-paises/paises.csv` (Gapminder 2007) y añade `latitud` y `longitud`.

Las coordenadas representativas proceden de [countries.csv de Google DSPL](https://developers.google.com/public-data/docs/canonical/countries_csv), [CSV original](https://github.com/google/dspl/blob/master/samples/google/canonical/countries.csv). Representan ubicaciones de referencia de países; no son lugares de observación ni límites administrativos.

`preparar-paises-mapa.R` documenta el cruce por códigos ISO2. Para regenerar el archivo, descargar el CSV original a `work/countries-google.csv` y ejecutar el script desde la raíz del repositorio. El archivo original de países permanece intacto.
