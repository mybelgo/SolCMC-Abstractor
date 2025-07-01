#!/bin/bash

# Script más robusto que evita que se cuelgue en consultas SMT lentas
# Usa timeout para limitar el tiempo de cada análisis

TIMEOUT_SECONDS=300  # 5 minutos por contrato

run_with_timeout() {
    local script=$1
    local contract=$2
    local extra_args="${3:-}"
    
    echo "=== Procesando: $contract ==="
    echo "Comando: timeout ${TIMEOUT_SECONDS}s ./$script $contract $extra_args"
    
    if timeout ${TIMEOUT_SECONDS}s ./$script $contract $extra_args; then
        echo "✓ Completado exitosamente: $contract"
    else
        local exit_code=$?
        if [ $exit_code -eq 124 ]; then
            echo "⚠ Timeout (${TIMEOUT_SECONDS}s): $contract - Análisis demasiado lento"
        else
            echo "✗ Error (código $exit_code): $contract"
        fi
    fi
    echo ""
}

# Azure optimizando
if true; then
    echo "=== AZURE OPTIMIZANDO ==="
    for version in corregidos originales; do
        for archivo in $(ls estados-predefinidos/azure); do
            nombre=$(basename "$archivo" .json)
            run_with_timeout "correr-optimizando.sh" "azure/$version/$nombre"
        done
    done
fi

# Azure con estados  
if false; then
    echo "=== AZURE CON ESTADOS ==="
    for version in corregidos originales; do
        for archivo in $(ls estados-predefinidos/azure); do
            nombre=$(basename "$archivo" .json)
            run_with_timeout "correr-con-estados.sh" "azure/$version/$nombre" "azure/$nombre"
        done
    done
fi

# Smartpulse optimizando
if false; then
    echo "=== SMARTPULSE OPTIMIZANDO ==="
    for archivo in $(ls contratos/smartpulse); do
        nombre=$(basename "$archivo" .sol)
        run_with_timeout "correr-optimizando.sh" "smartpulse/$nombre"
    done
fi

# Azure explorativo
if false; then
    echo "=== AZURE EXPLORATIVO ==="
    for version in corregidos originales; do
        for archivo in $(ls estados-predefinidos/azure); do
            nombre=$(basename "$archivo" .json)
            run_with_timeout "correr-explorativo.sh" "azure/$version/$nombre"
        done
    done
fi

# Sobreaproximación balance
if false; then
    echo "=== BALANCE TESTS ==="
    for caso in 0 no_0 todo nada; do
        run_with_timeout "correr-optimizando.sh" "otros/Balance_recibe_$caso"
    done
fi

echo "=== EXPERIMENTOS COMPLETADOS ==="
