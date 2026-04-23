
# Azure optimizando BMC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(basename "$archivo" .json)
		./correr-optimizando-bmc.sh azure/$version/$nombre azure/$nombre
	done
done fi

# Azure con estados BMC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(basename "$archivo" .json)
		./correr-con-estados-bmc.sh azure/$version/$nombre azure/$nombre azure/$nombre
	done
done fi

# Azure optimizando CHC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(basename "$archivo" .json)
		./correr-optimizando.sh azure/$version/$nombre azure/$nombre
	done
done fi

# Azure con estados CHC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/azure); do
    		nombre=$(basename "$archivo" .json)
		./correr-con-estados.sh azure/$version/$nombre azure/$nombre azure/$nombre
	done
done fi


# Smartpulse optimizando BMC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/smartpulse); do
    		nombre=$(basename "$archivo" .json)
		./correr-optimizando-bmc.sh smartpulse/$version/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse con estados BMC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/smartpulse); do
    		nombre=$(basename "$archivo" .json)
		./correr-con-estados-bmc.sh smartpulse/$version/$nombre smartpulse/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse optimizando CHC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/smartpulse); do
    		nombre=$(basename "$archivo" .json)
		./correr-optimizando.sh smartpulse/$version/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse con estados CHC
if false;
then for version in corregidos originales; do
	for archivo in $(ls estados-predefinidos/smartpulse); do
    		nombre=$(basename "$archivo" .json)
		./correr-con-estados.sh smartpulse/$version/$nombre smartpulse/$nombre smartpulse/$nombre
	done
done fi


# Sobreaproximación balance
if false;
then for caso in 0 no_0 todo nada; do
	./correr-optimizando.sh otros/Balance_recibe_$caso
done fi

