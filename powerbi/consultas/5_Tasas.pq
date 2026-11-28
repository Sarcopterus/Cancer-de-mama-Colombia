let
    // ── TRANSFORMACIÓN ───────────────────────────────────────────────────────────────────────
    // De formato ancho (un año por columna) a formato largo (una fila por territorio, tipo de
    // cáncer y año). Se usa "anular dinamización de OTRAS columnas": si el INC agrega 2020 o más
    // años, entran solos sin tocar la consulta.
    SoloClaves = Table.RemoveColumns(Base, {"TipoFuente", "TerritorioFuente"}),
    Largo = Table.UnpivotOtherColumns(SoloClaves, {"ClaveTerritorio", "ClaveTipo"}, "AñoTexto", "TasaTexto"),

    // Tipos de datos. El año sale del título de la columna. La tasa se convierte con cultura
    // en-US porque el archivo usa punto decimal: con la configuración regional de Colombia,
    // la detección automática leería 14.6 como 146.
    ConAño = Table.AddColumn(
        Largo, "Año", each try Int64.From(Text.Select([AñoTexto], {"0".."9"})) otherwise null, Int64.Type
    ),
    ConTasa = Table.AddColumn(
        ConAño, "Tasa", each try Number.FromText(Text.Trim([TasaTexto]), "en-US") otherwise null, type number
    ),

    // Validación: solo quedan años plausibles y tasas numéricas no negativas. Aquí se descartan
    // las 13 celdas sin dato de 2019 (orofaringe y nasofaringe en territorios pequeños).
    Validas = Table.SelectRows(
        ConTasa,
        each [Año] <> null and [Año] >= 1900 and [Año] <= 2100 and [Tasa] <> null and [Tasa] >= 0
    ),
    Resultado = Table.SelectColumns(Validas, {"ClaveTerritorio", "ClaveTipo", "Año", "Tasa"})
in
    Resultado
