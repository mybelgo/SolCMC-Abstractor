from typing import NamedTuple

class Estado(NamedTuple):
    nombre: str
    condición: str

class Función(NamedTuple):
	nombre: str
	precondición: str
	argumentos_con_tipos: str
	argumentos_sin_tipos: str
	es_pagable: bool

class Transición(NamedTuple):
	estado_partida: Estado
	estado_llegada: Estado
	función_tomada: Función

