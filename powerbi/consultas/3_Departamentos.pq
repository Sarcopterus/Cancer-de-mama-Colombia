let
    // Tabla de referencia: código DANE (DIVIPOLA), nombre para mostrar y región natural
    // predominante de cada territorio.
    Referencia = #table(
        type table [ClaveTerritorio = text, CodigoDANE = text, Departamento = text, Región = text],
        {
            {"amazonas", "91", "Amazonas", "Amazonía"},
            {"antioquia", "05", "Antioquia", "Andina"},
            {"arauca", "81", "Arauca", "Orinoquía"},
            {"sanandres", "88", "San Andrés y Providencia", "Caribe e Insular"},
            {"atlantico", "08", "Atlántico", "Caribe e Insular"},
            {"bogota", "11", "Bogotá, D.C.", "Andina"},
            {"bolivar", "13", "Bolívar", "Caribe e Insular"},
            {"boyaca", "15", "Boyacá", "Andina"},
            {"caldas", "17", "Caldas", "Andina"},
            {"caqueta", "18", "Caquetá", "Amazonía"},
            {"casanare", "85", "Casanare", "Orinoquía"},
            {"cauca", "19", "Cauca", "Pacífica"},
            {"cesar", "20", "Cesar", "Caribe e Insular"},
            {"choco", "27", "Chocó", "Pacífica"},
            {"cordoba", "23", "Córdoba", "Caribe e Insular"},
            {"cundinamarca", "25", "Cundinamarca", "Andina"},
            {"guainia", "94", "Guainía", "Amazonía"},
            {"guaviare", "95", "Guaviare", "Amazonía"},
            {"huila", "41", "Huila", "Andina"},
            {"guajira", "44", "La Guajira", "Caribe e Insular"},
            {"magdalena", "47", "Magdalena", "Caribe e Insular"},
            {"meta", "50", "Meta", "Orinoquía"},
            {"narino", "52", "Nariño", "Pacífica"},
            {"nortedesantander", "54", "Norte de Santander", "Andina"},
            {"putumayo", "86", "Putumayo", "Amazonía"},
            {"quindio", "63", "Quindío", "Andina"},
            {"risaralda", "66", "Risaralda", "Andina"},
            {"santander", "68", "Santander", "Andina"},
            {"sucre", "70", "Sucre", "Caribe e Insular"},
            {"tolima", "73", "Tolima", "Andina"},
            {"valledelcauca", "76", "Valle del Cauca", "Pacífica"},
            {"vaupes", "97", "Vaupés", "Amazonía"},
            {"vichada", "99", "Vichada", "Orinoquía"}
        }
    ),

    // La dimensión se arma con los territorios que realmente vienen en el archivo...
    Presentes = Table.Group(
        Base, {"ClaveTerritorio"}, {{"NombreFuente", each List.Min([TerritorioFuente]), type text}}
    ),
    // ...y se completa con la referencia. Si la fuente trajera un territorio nuevo, no se pierde:
    // aparece con su nombre original y la región "Sin clasificar".
    Cruce = Table.NestedJoin(
        Presentes, {"ClaveTerritorio"}, Referencia, {"ClaveTerritorio"}, "Ref", JoinKind.LeftOuter
    ),
    Expandida = Table.ExpandTableColumn(Cruce, "Ref", {"CodigoDANE", "Departamento", "Región"}),
    Resultado = Table.FromRecords(
        Table.TransformRows(
            Expandida,
            (r) => [
                ClaveTerritorio = r[ClaveTerritorio],
                CodigoDANE = r[CodigoDANE] ?? "00",
                Departamento = r[Departamento] ?? r[NombreFuente],
                Región = r[Región] ?? "Sin clasificar",
                NombreFuente = r[NombreFuente]
            ]
        ),
        type table [ClaveTerritorio = text, CodigoDANE = text, Departamento = text, Región = text, NombreFuente = text]
    ),
    Ordenada = Table.Sort(Resultado, {{"CodigoDANE", Order.Ascending}})
in
    Ordenada
