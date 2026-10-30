
# Azure epa_bmc
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-bmc.sh azure/$version/$nombre azure/$nombre
	done
done fi

# Azure states_bmc
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-bmc.sh azure/$version/$nombre azure/$nombre azure/$nombre
	done
done fi

# Azure epa_chc
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-chc.sh azure/$version/$nombre azure/$nombre
	done
done fi

# Azure states_chc
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-chc.sh azure/$version/$nombre azure/$nombre azure/$nombre
	done
done fi

# Azure epa_chc_echidna
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-chc-echidna.sh azure/$version/$nombre azure/$nombre
	done
done fi

# Azure states_chc_echidna
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-chc-echidna.sh azure/$version/$nombre azure/$nombre azure/$nombre
	done
done fi

# Azure epa_chc_explorativo
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/azure/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-chc-explorativo.sh azure/$version/$nombre azure/$nombre
	done
done fi


# Smartpulse epa_bmc
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-bmc.sh smartpulse/$version/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse states_bmc
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-bmc.sh smartpulse/$version/$nombre smartpulse/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse epa_chc
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-chc.sh smartpulse/$version/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse states_chc
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-chc.sh smartpulse/$version/$nombre smartpulse/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse epa_chc_echidna
if false;
then for version in corregidos; do
	for archivo in $(ls precondiciones/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-epa-chc-echidna.sh smartpulse/$version/$nombre smartpulse/$nombre
	done
done fi

# Smartpulse states_chc_echidna
if false;
then for version in corregidos; do
	for archivo in $(ls estados-predefinidos/smartpulse/*.json); do
    		nombre=$(basename "$archivo" .json)
		./correr-states-chc-echidna.sh smartpulse/$version/$nombre smartpulse/$nombre smartpulse/$nombre
	done
done fi


# Otros epa_bmc
if false;
then for archivo in $(ls precondiciones/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-epa-bmc.sh $nombre $nombre
done fi

# Otros states_bmc
if false;
then for archivo in $(ls estados-predefinidos/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-states-bmc.sh $nombre $nombre $nombre
done fi

# Otros epa_chc
if false;
then for archivo in $(ls precondiciones/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-epa-chc.sh $nombre $nombre
done fi

# Otros states_chc
if false;
then for archivo in $(ls estados-predefinidos/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-states-chc.sh $nombre $nombre $nombre
done fi

# Otros epa_chc_echidna
if false;
then for archivo in $(ls precondiciones/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-epa-chc-echidna.sh $nombre $nombre
done fi

# Otros states_chc_echidna
if false;
then for archivo in $(ls precondiciones/*.json); do
		nombre=$(basename "$archivo" .json)
	./correr-states-chc-echidna.sh $nombre $nombre
done fi
