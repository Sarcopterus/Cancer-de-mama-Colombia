let
    // Segundo origen, en otro formato (JSON): la ficha que el servidor escribe en cada
    // sincronización con datos.gov.co. Permite mostrar en el tablero de cuándo es cada cosa
    // y comprobar que Power BI cargó tantas filas como el servidor calculó.
    Ficha = Json.Document(Web.Contents(UrlServidor, [RelativePath = "datos/metadatos.json"]), 65001),

    // Las fechas vienen en UTC (formato ISO 8601) y se pasan a hora de Colombia (UTC-5).
    fxHoraColombia = (t as nullable text) as nullable datetime =>
        if t = null then null
        else DateTimeZone.RemoveZone(DateTimeZone.SwitchZone(DateTimeZone.FromText(t), -5)),
    Tabla = #table(
        type table [
            FuenteActualizada = nullable datetime,
            ServidorVerificado = nullable datetime,
            ModeloActualizado = datetime,
            FilasEsperadas = Int64.Type,
            HuellaArchivo = text
        ],
        {
            {
                fxHoraColombia(Ficha[conjunto][datos_actualizados]?),
                fxHoraColombia(Ficha[sincronizacion][ultima_verificacion]?),
                DateTimeZone.RemoveZone(DateTimeZone.SwitchZone(DateTimeZone.UtcNow(), -5)),
                Int64.From(Ficha[archivo][filas_esperadas_tras_etl]),
                Text.From(Ficha[archivo][sha256])
            }
        }
    )
in
    Tabla
