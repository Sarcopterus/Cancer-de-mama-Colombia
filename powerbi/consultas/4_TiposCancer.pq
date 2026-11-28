let
    // Tabla de referencia: nombre con la ortografía corregida (la fuente trae "Póstata", "Riñon",
    // "Amigdala"...) y bloque del capítulo II de la CIE-10 al que pertenece cada localización.
    Referencia = #table(
        type table [ClaveTipo = text, #"Tipo de cáncer" = text, #"Grupo CIE-10" = text],
        {
            {"labio", "Labio", "C00–C14 · Labio, cavidad oral y faringe"},
            {"lengua", "Lengua", "C00–C14 · Labio, cavidad oral y faringe"},
            {"cavidadoral", "Cavidad oral", "C00–C14 · Labio, cavidad oral y faringe"},
            {"glandulassalivares", "Glándulas salivales", "C00–C14 · Labio, cavidad oral y faringe"},
            {"amigdala", "Amígdala", "C00–C14 · Labio, cavidad oral y faringe"},
            {"orofaringe", "Orofaringe", "C00–C14 · Labio, cavidad oral y faringe"},
            {"nasofaringe", "Nasofaringe", "C00–C14 · Labio, cavidad oral y faringe"},
            {"hipofaringe", "Hipofaringe", "C00–C14 · Labio, cavidad oral y faringe"},
            {"faringenoespecifica", "Faringe no especificada", "C00–C14 · Labio, cavidad oral y faringe"},
            {"esofago", "Esófago", "C15–C26 · Órganos digestivos"},
            {"estomago", "Estómago", "C15–C26 · Órganos digestivos"},
            {"intestinodelgado", "Intestino delgado", "C15–C26 · Órganos digestivos"},
            {"colon", "Colon", "C15–C26 · Órganos digestivos"},
            {"recto", "Recto", "C15–C26 · Órganos digestivos"},
            {"ano", "Ano", "C15–C26 · Órganos digestivos"},
            {"higado", "Hígado", "C15–C26 · Órganos digestivos"},
            {"vesiculabiliaryotraspartesdelasviasbiliares", "Vesícula biliar y otras partes de las vías biliares", "C15–C26 · Órganos digestivos"},
            {"pancreas", "Páncreas", "C15–C26 · Órganos digestivos"},
            {"cavidadnasaloidomedioysenosparanasales", "Cavidad nasal, oído medio y senos paranasales", "C30–C39 · Órganos respiratorios e intratorácicos"},
            {"laringe", "Laringe", "C30–C39 · Órganos respiratorios e intratorácicos"},
            {"traqueabronquiosypulmon", "Tráquea, bronquios y pulmón", "C30–C39 · Órganos respiratorios e intratorácicos"},
            {"otrosorganostoraxicos", "Otros órganos torácicos", "C30–C39 · Órganos respiratorios e intratorácicos"},
            {"hueso", "Hueso", "C40–C41 · Hueso y cartílago"},
            {"melanomadepiel", "Melanoma de piel", "C43–C44 · Piel"},
            {"otroscanceresdepiel", "Otros cánceres de piel", "C43–C44 · Piel"},
            {"mesotelioma", "Mesotelioma", "C45–C49 · Tejidos mesoteliales y blandos"},
            {"sarcomadekaposi", "Sarcoma de Kaposi", "C45–C49 · Tejidos mesoteliales y blandos"},
            {"tejidoconjuntivoyotrostejidosblandos", "Tejido conjuntivo y otros tejidos blandos", "C45–C49 · Tejidos mesoteliales y blandos"},
            {"mama", "Mama", "C50 · Mama"},
            {"vulva", "Vulva", "C51–C58 · Órganos genitales femeninos"},
            {"vagina", "Vagina", "C51–C58 · Órganos genitales femeninos"},
            {"cuerpouterino", "Cuerpo uterino", "C51–C58 · Órganos genitales femeninos"},
            {"otrosorganosgenitalesfemeninos", "Otros órganos genitales femeninos", "C51–C58 · Órganos genitales femeninos"},
            {"placenta", "Placenta", "C51–C58 · Órganos genitales femeninos"},
            {"pene", "Pene", "C60–C63 · Órganos genitales masculinos"},
            {"postata", "Próstata", "C60–C63 · Órganos genitales masculinos"},
            {"testiculo", "Testículo", "C60–C63 · Órganos genitales masculinos"},
            {"otrosorganosgenitalesmasculinos", "Otros órganos genitales masculinos", "C60–C63 · Órganos genitales masculinos"},
            {"rinon", "Riñón", "C64–C68 · Vías urinarias"},
            {"pelvisrenal", "Pelvis renal", "C64–C68 · Vías urinarias"},
            {"ureter", "Uréter", "C64–C68 · Vías urinarias"},
            {"vejiga", "Vejiga", "C64–C68 · Vías urinarias"},
            {"otrosorganosurinarios", "Otros órganos urinarios", "C64–C68 · Vías urinarias"},
            {"ojo", "Ojo", "C69–C72 · Ojo, encéfalo y sistema nervioso central"},
            {"encefaloysistemanerviosocentral", "Encéfalo y sistema nervioso central", "C69–C72 · Ojo, encéfalo y sistema nervioso central"},
            {"tiroides", "Tiroides", "C73–C75 · Tiroides y otras glándulas endocrinas"},
            {"glandulasuprarrenal", "Glándula suprarrenal", "C73–C75 · Tiroides y otras glándulas endocrinas"},
            {"glandulasendocrinas", "Glándulas endocrinas", "C73–C75 · Tiroides y otras glándulas endocrinas"},
            {"linfomashodgkin", "Linfoma de Hodgkin", "C81–C96 · Tejido linfático y hematopoyético"},
            {"linfomasnohodgkin", "Linfoma no Hodgkin", "C81–C96 · Tejido linfático y hematopoyético"},
            {"mielomamultipleytumoresmalignosdecelulasplasmaticas", "Mieloma múltiple y tumores de células plasmáticas", "C81–C96 · Tejido linfático y hematopoyético"},
            {"enfermedadesinmunoproliferativas", "Enfermedades inmunoproliferativas", "C81–C96 · Tejido linfático y hematopoyético"},
            {"leucemiasmieloides", "Leucemias mieloides", "C81–C96 · Tejido linfático y hematopoyético"},
            {"leucemiasnoespecificas", "Leucemias no especificadas", "C81–C96 · Tejido linfático y hematopoyético"},
            {"otrostiposdecancerynoespecificados", "Otros tipos de cáncer y no especificados", "Otros y no especificados"},
            {"glandulassalivales", "Glándulas salivales", "C00–C14 · Labio, cavidad oral y faringe"},
            {"faringenoespecificada", "Faringe no especificada", "C00–C14 · Labio, cavidad oral y faringe"},
            {"otrosorganostoracicos", "Otros órganos torácicos", "C30–C39 · Órganos respiratorios e intratorácicos"},
            {"prostata", "Próstata", "C60–C63 · Órganos genitales masculinos"},
            {"linfomadehodgkin", "Linfoma de Hodgkin", "C81–C96 · Tejido linfático y hematopoyético"},
            {"linfomanohodgkin", "Linfoma no Hodgkin", "C81–C96 · Tejido linfático y hematopoyético"},
            {"mielomamultipleytumoresdecelulasplasmaticas", "Mieloma múltiple y tumores de células plasmáticas", "C81–C96 · Tejido linfático y hematopoyético"},
            {"leucemiasnoespecificadas", "Leucemias no especificadas", "C81–C96 · Tejido linfático y hematopoyético"}
        }
    ),

    Presentes = Table.Group(
        Base, {"ClaveTipo"}, {{"NombreFuente", each List.Min([TipoFuente]), type text}}
    ),
    Cruce = Table.NestedJoin(
        Presentes, {"ClaveTipo"}, Referencia, {"ClaveTipo"}, "Ref", JoinKind.LeftOuter
    ),
    Expandida = Table.ExpandTableColumn(Cruce, "Ref", {"Tipo de cáncer", "Grupo CIE-10"}),
    Resultado = Table.FromRecords(
        Table.TransformRows(
            Expandida,
            (r) => [
                ClaveTipo = r[ClaveTipo],
                #"Tipo de cáncer" = Record.Field(r, "Tipo de cáncer") ?? r[NombreFuente],
                #"Grupo CIE-10" = Record.Field(r, "Grupo CIE-10") ?? "Sin clasificar",
                NombreFuente = r[NombreFuente]
            ]
        ),
        type table [ClaveTipo = text, #"Tipo de cáncer" = text, #"Grupo CIE-10" = text, NombreFuente = text]
    ),
    Ordenada = Table.Sort(Resultado, {{"Tipo de cáncer", Order.Ascending}})
in
    Ordenada
