contrato=$1
estados=$2
precondiciones=$3

./correr-epa-bmc.sh $contrato $precondiciones
./correr-states-bmc.sh $contrato $estados $precondiciones
./correr-epa-chc.sh $contrato $precondiciones
./correr-states-chc.sh $contrato $estados $precondiciones
