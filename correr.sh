contrato=$1
estados=$2
precondiciones=$3

./correr-optimizando-bmc.sh $contrato $precondiciones
./correr-con-estados-bmc.sh $contrato $estados $precondiciones
./correr-optimizando.sh $contrato $precondiciones
./correr-con-estados.sh $contrato $estados $precondiciones
