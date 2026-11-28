# Mapa de departamentos de Colombia

Formas de los 32 departamentos y Bogotá, D.C., para el objeto visual «Mapa de formas» de Power BI.

- `colombia_departamentos.topojson`: versión liviana (23 KB), la recomendada.
- `colombia_departamentos.geojson`: las mismas formas en GeoJSON.

Cada forma trae dos claves: `name`, con el mismo nombre que usa la columna `Departamentos[Departamento]` del modelo (por ejemplo «Bogotá, D.C.» o «San Andrés y Providencia»), y `codigo`, con el código DANE de dos dígitos.

**Fuente de los límites:** DANE, Marco Geoestadístico Nacional 2018, nivel departamental, en la versión simplificada que publica [caticoa3/colombia_mapa](https://github.com/caticoa3/colombia_mapa). Aquí solo se renombraron las claves y se convirtió el archivo a TopoJSON. Es un mapa para visualización: no sirve para medir áreas ni límites.
