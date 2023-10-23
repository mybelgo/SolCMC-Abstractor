from typing import NamedTuple

class Estado(NamedTuple):
    nombre: str
    condicion: str

class Funcion(NamedTuple):
	nombre: str
	precondicion: str
	argumentos_con_tipos: str
	argumentos_sin_tipos: str

class Transicion(NamedTuple):
	estado_partida: Estado
	estado_llegada: Estado
	funcion_tomada: Funcion

