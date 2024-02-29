
# Azure optimizando
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(echo $archivo | head --bytes -6)
		./correr-optimizando.sh azure/$version/$nombre
	done
done fi

# Azure con estados
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(echo $archivo | head --bytes -6)
		./correr-con-estados.sh azure/$version/$nombre azure/$nombre
	done
done fi


# Smartpulse optimizando
if true;
then for archivo in $(ls contratos/smartpulse); do
    nombre=$(echo $archivo | head --bytes -5)
	./correr-optimizando.sh smartpulse/$nombre
done fi


# Azure explorativo
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(echo $archivo | head --bytes -6)
		./correr-explorativo.sh azure/$version/$nombre
	done
done fi


# Sobreaproximación balance
if false;
then for caso in 0 no_0 todo nada; do
	./correr-optimizando.sh otros/Balance_recibe_$caso
done fi

