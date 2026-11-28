let
    // ── EXTRACCIÓN ───────────────────────────────────────────────────────────────────────────
    // El archivo está en nuestro servidor web. La dirección del servidor va en el parámetro
    // UrlServidor y la ruta del archivo en RelativePath: así el servicio de Power BI reconoce
    // el origen y permite programar la actualización.
    Origen = Csv.Document(
        Web.Contents(UrlServidor, [RelativePath = "datos/tasa_mortalidad_cancer_inc.csv"]),
        [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv]
    ),
    Encabezados = Table.PromoteHeaders(Origen, [PromoteAllScalars = true]),

    // Las dos primeras columnas se renombran por posición y no por nombre: los títulos traen
    // tildes y podrían cambiar de grafía; su posición no.
    Columnas = Table.ColumnNames(Encabezados),
    Renombradas = Table.RenameColumns(
        Encabezados,
        {{Columnas{0}, "TipoFuente"}, {Columnas{1}, "TerritorioFuente"}}
    ),

    // ── LIMPIEZA ─────────────────────────────────────────────────────────────────────────────
    // 1. Texto: sin caracteres de control, sin espacios al borde y sin espacios dobles.
    fxLimpiar = (t as nullable text) as text =>
        Text.Combine(List.Select(Text.Split(Text.Trim(Text.Clean(t ?? "")), " "), each _ <> ""), " "),
    TextoLimpio = Table.TransformColumns(
        Renombradas,
        {{"TipoFuente", fxLimpiar, type text}, {"TerritorioFuente", fxLimpiar, type text}}
    ),

    // 2. Filas que no son datos: el archivo trae 4 títulos de gráfico incrustados (en Hígado,
    //    Leucemias no específicas, Pene y Placenta) con ceros en todos los años.
    SinTitulos = Table.SelectRows(
        TextoLimpio,
        each [TerritorioFuente] <> ""
            and Text.Length([TerritorioFuente]) <= 60
            and not Text.StartsWith([TerritorioFuente], "Tasa de mortalidad", Comparer.OrdinalIgnoreCase)
    ),

    // 3. Claves normalizadas: minúsculas, sin tildes y solo letras. Con esto
    //    "Archipiélago de San Andrés, Providencia" y "Archipiélago de San Andrés. Providencia"
    //    (el archivo usa las dos) quedan como un único territorio.
    fxClave = (t as text) as text =>
        let
            Minusculas = Text.Lower(t),
            SinTildes = List.Accumulate(
                {{"á", "a"}, {"é", "e"}, {"í", "i"}, {"ó", "o"}, {"ú", "u"}, {"ü", "u"}, {"ñ", "n"}},
                Minusculas,
                (estado, par) => Text.Replace(estado, par{0}, par{1})
            )
        in
            Text.Select(SinTildes, {"a".."z"}),
    fxClaveTerritorio = (t as text) as text =>
        let
            k = fxClave(t)
        in
            if Text.Contains(k, "sanandres") then "sanandres"
            else if Text.StartsWith(k, "bogota") then "bogota"
            else if Text.Contains(k, "guajira") then "guajira"
            else k,
    ConClaveTerritorio = Table.AddColumn(
        SinTitulos, "ClaveTerritorio", each fxClaveTerritorio([TerritorioFuente]), type text
    ),
    ConClaves = Table.AddColumn(ConClaveTerritorio, "ClaveTipo", each fxClave([TipoFuente]), type text)
in
    ConClaves
