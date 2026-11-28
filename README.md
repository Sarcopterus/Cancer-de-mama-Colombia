# Mortalidad por cáncer de mama en Colombia, 1997–2019

Tablero en Power BI sobre la mortalidad por cáncer de mama en los 33 territorios de Colombia, hecho con datos abiertos del Instituto Nacional de Cancerología. Es la actividad 5 del módulo 3 (Datos) de Nivelación en Informática Biomédica, Maestría en Informática Biomédica, Universidad El Bosque.

Autor: Miguel Alonso Abadia Manrique.

- **Documento HTML con el tablero:** https://sarcopterus.github.io/Cancer-de-mama-Colombia/
- **Conjunto de datos servido desde aquí:** https://sarcopterus.github.io/Cancer-de-mama-Colombia/datos/tasa_mortalidad_cancer_inc.csv
- **Ficha de la última sincronización:** https://sarcopterus.github.io/Cancer-de-mama-Colombia/datos/metadatos.json

## De dónde salen los datos

| | |
| --- | --- |
| Conjunto | [Tasa de mortalidad por tipo de cáncer](https://www.datos.gov.co/d/64it-izw2) (`64it-izw2`) |
| Entidad | E.S.E. Instituto Nacional de Cancerología |
| Contenido | Tasa cruda de mortalidad por 100.000 personas-año, por territorio y tipo de cáncer |
| Cobertura | 32 departamentos y Bogotá D.C., 1997 a 2019, 55 tipos de cáncer |
| Formato | CSV en UTF-8, separado por comas, con punto decimal; 1.819 filas y 25 columnas |
| Licencia | Creative Commons Atribución-CompartirIgual 4.0 |

La copia de `datos/` es el archivo tal como lo entrega el portal. No se edita a mano.

## Cómo se mantiene al día

```
datos.gov.co ──(cada 6 horas)──▶ este repositorio ──(GitHub Pages)──▶ Power BI ──▶ documento HTML
```

1. El flujo [`actualizar-datos.yml`](.github/workflows/actualizar-datos.yml) corre cada 6 horas y ejecuta [`scripts/sincronizar.py`](scripts/sincronizar.py).
2. El script descarga el CSV oficial y comprueba que sea el conjunto esperado: codificación, encabezado, columnas de año, número de filas y que todas las tasas sean numéricas. Si algo falla, termina con error y deja intacta la copia publicada.
3. Solo reemplaza el archivo cuando su huella SHA-256 cambió. Cada reemplazo queda como un commit, de modo que el historial del repositorio es también el historial de versiones del dato.
4. En cada revisión actualiza `datos/metadatos.json` con la ficha del conjunto, el perfil del archivo y la fecha de verificación.
5. Power BI Service lee el archivo desde GitHub Pages con actualización programada diaria.

El flujo también se puede lanzar a mano desde la pestaña **Actions**.

## Qué hay en el repositorio

| Ruta | Contenido |
| --- | --- |
| `index.html` | Documento HTML con el tablero insertado, los hallazgos y el proceso |
| `datos/tasa_mortalidad_cancer_inc.csv` | Copia del conjunto de datos |
| `datos/metadatos.json` | Ficha de la última sincronización |
| `scripts/sincronizar.py` | Descarga, validación y comparación con la fuente (solo biblioteca estándar de Python) |
| `.github/workflows/actualizar-datos.yml` | Tarea programada |
| `powerbi/consultas/` | Consultas de Power Query (M), una por archivo |
| `powerbi/medidas.dax` | Medidas DAX y consulta de control |
| `powerbi/modelo.tmdl` | Todo el modelo en un solo script para la vista TMDL: consultas, tablas, relaciones y medidas |
| `powerbi/tema_cancer_mama.json` | Tema de colores opcional para el informe |
| `mapa/` | Mapa de departamentos (TopoJSON y GeoJSON), listo por si se agrega un mapa de formas |

## El modelo en Power BI

El archivo original viene en formato ancho (un año por columna) y con algunos defectos. Las consultas de `powerbi/consultas/` hacen lo siguiente:

- Retiran 4 filas que no son datos sino títulos de gráfico exportados por error.
- Unifican un territorio que aparece escrito de dos formas («Archipiélago de San Andrés, Providencia» y «Archipiélago de San Andrés. Providencia»).
- Corrigen la ortografía de varios tipos de cáncer («Póstata», «Riñon», «Amigdala») conservando el nombre original en una columna aparte.
- Pasan la tabla a formato largo: de 1.819 filas por 25 columnas a 41.732 filas, una por territorio, tipo de cáncer y año.
- Convierten las tasas con cultura `en-US`, porque con la configuración regional de Colombia el punto decimal se interpreta mal.

El resultado es un modelo en estrella:

| Tabla | Papel | Filas |
| --- | --- | --- |
| `Tasas` | Hechos: territorio, tipo de cáncer, año y tasa | 41.732 |
| `Departamentos` | Dimensión: código DANE, nombre y región natural | 33 |
| `TiposCancer` | Dimensión: nombre corregido y bloque de la CIE-10 | 55 |
| `Trazabilidad` | Ficha de sincronización leída de `metadatos.json` | 1 |

El modelo incluye medidas de control (carpeta «Control de calidad») que comparan las filas cargadas con las que el script del servidor calculó de forma independiente.

Todo el modelo se arma de una vez pegando `powerbi/modelo.tmdl` en la vista TMDL de Power BI Desktop y pulsando **Aplicar**; después se actualizan los datos con acceso anónimo al servidor.

El informe tiene una página con tres gráficos y un filtro por tipo de cáncer (abre en mama):

- **Líneas:** tendencia de la tasa mediana por región, 1997–2019.
- **Barras:** los 33 territorios ordenados por la tasa del último año.
- **Dispersión:** tasa de 1997 frente a la de 2019 en cada departamento, con color por región.

## Limitaciones de los datos

- Son tasas crudas, sin ajuste por edad. No sirven para comparar riesgo entre territorios con estructuras de edad distintas.
- La ficha del conjunto dice «ambos sexos», pero las cifras de mama coinciden con tasas por 100.000 mujeres publicadas por las secretarías de salud.
- No hay fila de total nacional ni población, así que no se puede calcular una tasa del país. El tablero resume con la mediana de los territorios.
- El conjunto no incluye cuello uterino, ovario ni leucemia linfoide.
- La serie termina en 2019.

## Licencia y cita

Datos: Instituto Nacional de Cancerología E.S.E., «Tasa de mortalidad por tipo de cáncer», Datos Abiertos de Colombia, licencia CC BY-SA 4.0. El resto del contenido de este repositorio se comparte bajo la misma licencia.
