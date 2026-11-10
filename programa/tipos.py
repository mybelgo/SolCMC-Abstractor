"""Tipos de datos inmutables de la abstracción: estados, funciones y transiciones."""
from typing import NamedTuple


class Estado(NamedTuple):
    """Estado abstracto: un nombre y una condición Solidity sobre el estado concreto."""
    nombre: str
    condición: str
    parámetros: str = ""


class Función(NamedTuple):
    """Función mutadora del contrato junto con su precondición de habilitación."""
    nombre: str
    precondición: str
    argumentos_con_tipos: str
    argumentos_sin_tipos: str
    es_pagable: bool

    def __str__(self):
        return f"{self.nombre}({self.argumentos_sin_tipos});"


class Transición(NamedTuple):
    """Transición candidata entre dos estados; `función_tomada` es None si no hay llamada."""
    estado_partida: Estado
    estado_llegada: Estado
    función_tomada: Función
