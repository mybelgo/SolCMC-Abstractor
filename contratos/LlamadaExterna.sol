// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Ejemplo mínimo del tratamiento de las llamadas externas en SolCMC.
// En ambos contratos, x solo se asigna en el constructor, de modo que el assert de f vale siempre.
// CHC lo prueba. BMC informa una violación, porque tras la llamada deja libre el estado del contrato.

interface IToken {
    function transfer(address to, uint256 amount) external returns (bool);
}

contract Token is IToken {
    mapping(address => uint256) balances;

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balances[msg.sender] >= amount);
        balances[msg.sender] -= amount;
        balances[to] += amount;
        return true;
    }
}

// El contrato llamado es una interfaz, sin código.
contract LlamadaAInterfaz {
    IToken token;
    uint x;

    constructor(IToken t) {
        token = t;
        x = 1;
    }

    function f(address to, uint256 amount) public {
        require(x == 1);
        token.transfer(to, amount);
        assert(x == 1);  // LlamadaAInterfaz
    }
}

// El contrato llamado tiene su implementación en el mismo archivo.
contract LlamadaAContrato {
    Token token;
    uint x;

    constructor(Token t) {
        token = t;
        x = 1;
    }

    function f(address to, uint256 amount) public {
        require(x == 1);
        token.transfer(to, amount);
        assert(x == 1);  // LlamadaAContrato
    }
}
