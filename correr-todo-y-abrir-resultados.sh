source ambiente/bin/activate
for archivo in $(ls -v contratos); do
    nombre=$( echo $archivo | head --bytes -5)

    python3 programa/generar_abstraccion.py contratos/$nombre.sol resultados/$nombre-estados-manuales \
        --estados-manuales estados-manuales/$nombre.json ;
    xdg-open resultados/$nombre-estados-manuales/abstraccion.dot.pdf ;

    python3 programa/generar_abstraccion.py contratos/$nombre.sol resultados/$nombre ;
    xdg-open resultados/$nombre/abstraccion.dot.pdf ;
done
