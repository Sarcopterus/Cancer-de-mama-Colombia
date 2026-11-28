#!/usr/bin/env python3
"""Mantiene al día la copia del conjunto de datos que publica este repositorio.

Qué hace, en orden:
  1. Descarga el CSV oficial desde datos.gov.co (el mismo archivo que entrega
     el botón «Exportar» del portal) y la ficha del conjunto.
  2. Valida que lo descargado sea realmente el conjunto esperado. Si la
     descarga llega vacía, cortada o con otra estructura, el proceso termina
     con error y NO toca la copia publicada: Power BI sigue leyendo la última
     versión buena.
  3. Compara la huella SHA-256 con la de la copia publicada. Solo reemplaza
     el archivo cuando el contenido cambió.
  4. Escribe datos/metadatos.json con la ficha, el perfil del archivo y la
     fecha de la última verificación.

Solo usa la biblioteca estándar de Python, así que no hay nada que instalar.
"""
from __future__ import annotations

import csv
import hashlib
import io
import json
import os
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ID_CONJUNTO = "64it-izw2"
# FUENTE_BASE solo se cambia en las pruebas, para apuntar a un servidor local.
FUENTE_BASE = os.environ.get("FUENTE_BASE", "https://www.datos.gov.co").rstrip("/")
URL_CSV = f"{FUENTE_BASE}/api/views/{ID_CONJUNTO}/rows.csv?accessType=DOWNLOAD"
URL_FICHA = f"{FUENTE_BASE}/api/views/{ID_CONJUNTO}.json"
URL_PUBLICA = f"https://www.datos.gov.co/d/{ID_CONJUNTO}"

RAIZ = Path(os.environ.get("RAIZ_REPO", Path(__file__).resolve().parent.parent))
RUTA_CSV = RAIZ / "datos" / "tasa_mortalidad_cancer_inc.csv"
RUTA_META = RAIZ / "datos" / "metadatos.json"

AGENTE = "Cancer-de-mama-Colombia/1.0 (GitHub Actions; trabajo academico)"
REINTENTOS = 4
ESPERA_INICIAL_S = float(os.environ.get("ESPERA_INICIAL_S", "5"))


class DescargaInvalida(Exception):
    """Lo descargado no cumple las condiciones mínimas para publicarse."""


def ahora_utc() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def epoca_a_iso(valor) -> str | None:
    try:
        return datetime.fromtimestamp(int(valor), timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    except (TypeError, ValueError, OSError, OverflowError):
        return None


def descargar(url: str) -> bytes:
    """Descarga con reintentos y espera creciente (5 s, 15 s, 45 s)."""
    ultimo_error: Exception | None = None
    for intento in range(1, REINTENTOS + 1):
        try:
            peticion = urllib.request.Request(url, headers={"User-Agent": AGENTE, "Accept": "*/*"})
            with urllib.request.urlopen(peticion, timeout=90) as respuesta:
                return respuesta.read()
        except (urllib.error.URLError, TimeoutError, ConnectionError, OSError) as error:
            ultimo_error = error
            if intento < REINTENTOS:
                espera = ESPERA_INICIAL_S * 3 ** (intento - 1)
                print(f"  intento {intento} falló ({error}); reintento en {espera:.0f} s")
                time.sleep(espera)
    raise DescargaInvalida(f"No fue posible descargar {url}: {ultimo_error}")


def es_titulo_incrustado(territorio: str) -> bool:
    """El archivo trae algunas filas que son títulos de gráfico, no datos."""
    t = territorio.strip()
    return t.casefold().startswith("tasa de mortalidad") or len(t) > 60


def clave(texto: str) -> str:
    """Misma normalización que usa Power Query: minúsculas, sin tildes, solo letras."""
    t = texto.lower()
    for con, sin in (("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u"), ("ü", "u"), ("ñ", "n")):
        t = t.replace(con, sin)
    return "".join(c for c in t if "a" <= c <= "z")


def validar_y_perfilar(contenido: bytes) -> dict:
    """Comprueba la estructura del CSV y devuelve su perfil."""
    if len(contenido) < 50_000:
        raise DescargaInvalida(f"El archivo pesa {len(contenido)} bytes; se esperaban cerca de 200.000.")
    try:
        texto = contenido.decode("utf-8-sig")
    except UnicodeDecodeError as error:
        raise DescargaInvalida(f"El archivo no está en UTF-8: {error}") from error

    filas = [fila for fila in csv.reader(io.StringIO(texto, newline="")) if fila]
    if len(filas) < 2:
        raise DescargaInvalida("El archivo no trae filas de datos.")
    encabezado, datos = filas[0], filas[1:]

    if len(encabezado) < 10:
        raise DescargaInvalida(f"Solo hay {len(encabezado)} columnas; se esperaban 25.")
    if "tipo" not in encabezado[0].casefold() or "locali" not in encabezado[1].casefold():
        raise DescargaInvalida(f"Encabezado inesperado: {encabezado[:2]}")

    anios = []
    for nombre in encabezado[2:]:
        digitos = "".join(c for c in nombre if c.isdigit())
        if len(digitos) == 4 and 1900 <= int(digitos) <= 2100:
            anios.append(int(digitos))
    if len(anios) < 20:
        raise DescargaInvalida(f"Solo se reconocen {len(anios)} columnas de año; se esperaban 23 o más.")

    desiguales = [n for n, fila in enumerate(datos, start=2) if len(fila) != len(encabezado)]
    if desiguales:
        raise DescargaInvalida(f"{len(desiguales)} filas no tienen {len(encabezado)} campos (primera: línea {desiguales[0]}).")
    if len(datos) < 1500:
        raise DescargaInvalida(f"Solo hay {len(datos)} filas; se esperaban cerca de 1.819.")

    titulos = [fila for fila in datos if es_titulo_incrustado(fila[1])]
    validas = [fila for fila in datos if not es_titulo_incrustado(fila[1])]
    mama = [fila for fila in validas if clave(fila[0]) == "mama"]
    if len(mama) < 30:
        raise DescargaInvalida(f"Solo hay {len(mama)} filas de cáncer de mama; se esperaban 33.")

    celdas_vacias = 0
    celdas_no_numericas = 0
    for fila in validas:
        for valor in fila[2:]:
            v = valor.strip()
            if v == "":
                celdas_vacias += 1
            else:
                try:
                    float(v)
                except ValueError:
                    celdas_no_numericas += 1
    if celdas_no_numericas:
        raise DescargaInvalida(f"{celdas_no_numericas} celdas de tasa no son numéricas.")

    columnas_anio = len(encabezado) - 2
    return {
        "bytes": len(contenido),
        "sha256": hashlib.sha256(contenido).hexdigest(),
        "codificacion": "UTF-8 con BOM" if contenido.startswith(b"\xef\xbb\xbf") else "UTF-8",
        "fin_de_linea": "CRLF" if b"\r\n" in contenido else "LF",
        "filas": len(datos),
        "columnas": len(encabezado),
        "anio_inicial": min(anios),
        "anio_final": max(anios),
        "columnas_de_anio": columnas_anio,
        "filas_que_son_titulos": len(titulos),
        "combinaciones_validas": len(validas),
        "tipos_de_cancer": len({clave(fila[0]) for fila in validas}),
        "territorios": len({clave(fila[1]) for fila in validas}),
        "nombres_de_territorio_distintos": len({fila[1].strip() for fila in validas}),
        "celdas_sin_dato": celdas_vacias,
        "filas_esperadas_tras_etl": len(validas) * columnas_anio - celdas_vacias,
    }


def leer_ficha() -> dict:
    """La ficha es información complementaria: si falla, no detiene la sincronización."""
    try:
        ficha = json.loads(descargar(URL_FICHA).decode("utf-8"))
    except (DescargaInvalida, ValueError) as error:
        print(f"  aviso: no se pudo leer la ficha del conjunto ({error})")
        return {}
    personalizados = (ficha.get("metadata") or {}).get("custom_fields") or {}
    datos_info = personalizados.get("Información de Datos") or {}
    return {
        "nombre": ficha.get("name"),
        "entidad": ficha.get("attribution"),
        "licencia": (ficha.get("license") or {}).get("name"),
        "frecuencia_declarada": datos_info.get("Frecuencia de Actualización"),
        "cobertura": datos_info.get("Cobertura Geográfica"),
        "datos_actualizados": epoca_a_iso(ficha.get("rowsUpdatedAt")),
        "ficha_modificada": epoca_a_iso(ficha.get("viewLastModified")),
    }


def leer_metadatos_previos() -> dict:
    try:
        return json.loads(RUTA_META.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def informar_a_github(**salidas: str) -> None:
    destino = os.environ.get("GITHUB_OUTPUT")
    if destino:
        with open(destino, "a", encoding="utf-8") as archivo:
            for nombre, valor in salidas.items():
                archivo.write(f"{nombre}={valor}\n")


def principal() -> int:
    momento = ahora_utc()
    print(f"Sincronización {momento}")
    print(f"  fuente: {URL_CSV}")

    contenido = descargar(URL_CSV)
    perfil = validar_y_perfilar(contenido)
    print(f"  descarga válida: {perfil['filas']} filas, {perfil['columnas']} columnas, {perfil['bytes']} bytes")

    previos = leer_metadatos_previos()
    huella_previa = (previos.get("archivo") or {}).get("sha256")
    hay_copia = RUTA_CSV.exists()
    cambio = (not hay_copia) or huella_previa != perfil["sha256"]
    if hay_copia and huella_previa is None:
        cambio = hashlib.sha256(RUTA_CSV.read_bytes()).hexdigest() != perfil["sha256"]

    ficha_nueva = leer_ficha()
    ficha = {**(previos.get("conjunto") or {}), **{k: v for k, v in ficha_nueva.items() if v is not None}}
    ficha.update({"id": ID_CONJUNTO, "url": URL_PUBLICA, "descarga": f"https://www.datos.gov.co/api/views/{ID_CONJUNTO}/rows.csv?accessType=DOWNLOAD"})

    sinc_previa = previos.get("sincronizacion") or {}
    ultima_verificacion = sinc_previa.get("ultima_verificacion") or ""
    verificado_hoy = ultima_verificacion[:10] == momento[:10]
    publicar = cambio or not verificado_hoy or not RUTA_META.exists()

    if cambio:
        RUTA_CSV.parent.mkdir(parents=True, exist_ok=True)
        RUTA_CSV.write_bytes(contenido)
        mensaje = "datos: nueva versión publicada en datos.gov.co" if hay_copia else "datos: primera copia del conjunto 64it-izw2"
        print(f"  {'se reemplazó' if hay_copia else 'se creó'} {RUTA_CSV.relative_to(RAIZ)}")
    else:
        mensaje = "datos: verificación diaria, sin cambios en la fuente"
        print("  la fuente no ha cambiado")

    if publicar:
        metadatos = {
            "conjunto": ficha,
            "archivo": {"ruta": "datos/tasa_mortalidad_cancer_inc.csv", "formato": "CSV, separado por comas, punto decimal", **perfil},
            "sincronizacion": {
                "ultima_verificacion": momento,
                "ultimo_cambio_detectado": momento if cambio else sinc_previa.get("ultimo_cambio_detectado"),
                "resultado": "archivo actualizado" if cambio else "sin cambios",
                "frecuencia": "cada 6 horas (GitHub Actions)",
            },
        }
        RUTA_META.write_text(json.dumps(metadatos, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"  se actualizó {RUTA_META.relative_to(RAIZ)}")
    else:
        print("  ya hay una verificación registrada hoy; no se publica nada")

    informar_a_github(publicar="true" if publicar else "false", mensaje=mensaje)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(principal())
    except DescargaInvalida as error:
        print(f"::error::La copia publicada no se modificó. {error}")
        sys.exit(1)
