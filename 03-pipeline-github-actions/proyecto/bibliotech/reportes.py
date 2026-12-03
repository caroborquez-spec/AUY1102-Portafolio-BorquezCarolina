
"""Reportes para la jefatura de la biblioteca."""

import ast
import json
import operator
import shutil
from pathlib import Path


def calcular_indicador(formula, datos):
    """Calcula un indicador usando operaciones aritmÃ©ticas permitidas."""
    operadores = {
        ast.Add: operator.add,
        ast.Sub: operator.sub,
        ast.Mult: operator.mul,
        ast.Div: operator.truediv,
    }

    def evaluar(nodo):
        if isinstance(nodo, ast.Expression):
            return evaluar(nodo.body)

        if isinstance(nodo, ast.Constant):
            if isinstance(nodo.value, (int, float)):
                return nodo.value
            raise ValueError("Constante no permitida.")

        if isinstance(nodo, ast.Name):
            if nodo.id not in datos:
                raise ValueError("Variable no permitida.")
            valor = datos[nodo.id]
            if not isinstance(valor, (int, float)):
                raise ValueError("El indicador requiere valores numÃ©ricos.")
            return valor

        if isinstance(nodo, ast.BinOp) and type(nodo.op) in operadores:
            return operadores[type(nodo.op)](
                evaluar(nodo.left), evaluar(nodo.right)
            )

        if isinstance(nodo, ast.UnaryOp) and isinstance(
            nodo.op, (ast.UAdd, ast.USub)
        ):
            valor = evaluar(nodo.operand)
            return valor if isinstance(nodo.op, ast.UAdd) else -valor

        raise ValueError("La fÃ³rmula contiene una operaciÃ³n no permitida.")

    arbol = ast.parse(formula, mode="eval")
    return evaluar(arbol)


def exportar_respaldo(nombre_archivo):
    """Copia la base de datos a la carpeta de respaldos."""
    base = Path("biblioteca.db").resolve()
    carpeta = Path("respaldos").resolve()
    destino = (carpeta / nombre_archivo).resolve()

    if destino.parent != carpeta or destino.name != nombre_archivo:
        raise ValueError("Nombre de archivo de respaldo no vÃ¡lido.")

    if not base.is_file():
        raise FileNotFoundError("No se encontrÃ³ la base de datos.")

    carpeta.mkdir(parents=True, exist_ok=True)
    shutil.copy2(base, destino)


def leer_configuracion(ruta):
    """Lee la configuraciÃ³n del sistema desde un archivo JSON."""
    try:
        with open(ruta, encoding="utf-8") as archivo:
            configuracion = json.load(archivo)
        return configuracion
    except (OSError, json.JSONDecodeError):
        return {}
