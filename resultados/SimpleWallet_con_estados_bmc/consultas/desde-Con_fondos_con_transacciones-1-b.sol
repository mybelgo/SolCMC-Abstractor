// SPDX-License-Identifier: MIT
// Adapted from https://solidity-by-example.org/app/multi-sig-wallet/
// Source: https://github.com/blockchain-unica/rosetta-smart-contracts/blob/main/contracts/simple_wallet/ethereum/solidity/simple_wallet.sol 

pragma solidity ^0.8.0;

contract SimpleWallet{

    struct Transaction {
        address to;
        uint value;
        bytes data;
        bool executed;
    }

    Transaction[] public transactions;
    address payable private owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner");
        _;
    }

    function _constructor_(address payable _owner) el_constructor public {
        require(_owner != address(0), "Invalid address.");
        owner = _owner;
        }

    function deposit() fue_construido  public payable {}

    function createTransaction(address _to, uint _value, bytes memory _data) fue_construido  public onlyOwner {
        uint txId = transactions.length;
        transactions.push(
            Transaction({
                to: _to,
                value: _value,
                data: _data,
                executed: false
            })
        );
    }

    function executeTransaction(uint _txId) fue_construido  public onlyOwner {
        require(_txId < transactions.length, "Transaction does not exist.");
        require(!transactions[_txId].executed, "Transaction already executed.");

        //Transaction storage
        Transaction memory transaction = transactions[_txId];
        require(transaction.value < address(this).balance, "Insufficient funds.");
        transaction.executed = true;
        (bool success, ) = transaction.to.call{value: transaction.value}(
            transaction.data
        );
        require(success, "Transfer failed.");
   }


    function withdraw() fue_construido  public onlyOwner {
        uint withdraw_value = address(this).balance;
        (bool success, ) = owner.call{value: withdraw_value}("");
        require(success, "Transfer failed.");
    }


	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public payable {
		// (Con fondos, con transacciones) ---deposit--> (Sin fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		deposit();
		assert(!(address(this).balance == 0 && transactions.length == 0));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (Con fondos, con transacciones) ---deposit--> (Con fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		deposit();
		assert(!(address(this).balance > 0 && transactions.length == 0));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (Con fondos, con transacciones) ---deposit--> (Sin fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		deposit();
		assert(!(address(this).balance == 0 && transactions.length > 0));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (Con fondos, con transacciones) ---deposit--> (Con fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		deposit();
		assert(!(address(this).balance > 0 && transactions.length > 0));  // Consulta 3
	}

	function consulta_4(address _to, uint _value, bytes memory _data) consulta public {
		// (Con fondos, con transacciones) ---createTransaction--> (Sin fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(address(this).balance == 0 && transactions.length == 0));  // Consulta 4
	}

	function consulta_5(address _to, uint _value, bytes memory _data) consulta public {
		// (Con fondos, con transacciones) ---createTransaction--> (Con fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(address(this).balance > 0 && transactions.length == 0));  // Consulta 5
	}

	function consulta_6(address _to, uint _value, bytes memory _data) consulta public {
		// (Con fondos, con transacciones) ---createTransaction--> (Sin fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(address(this).balance == 0 && transactions.length > 0));  // Consulta 6
	}

	function consulta_7(address _to, uint _value, bytes memory _data) consulta public {
		// (Con fondos, con transacciones) ---createTransaction--> (Con fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(address(this).balance > 0 && transactions.length > 0));  // Consulta 7
	}

	function consulta_8(uint _txId) consulta public {
		// (Con fondos, con transacciones) ---executeTransaction--> (Sin fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		executeTransaction(_txId);
		assert(!(address(this).balance == 0 && transactions.length == 0));  // Consulta 8
	}

	function consulta_9(uint _txId) consulta public {
		// (Con fondos, con transacciones) ---executeTransaction--> (Con fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		executeTransaction(_txId);
		assert(!(address(this).balance > 0 && transactions.length == 0));  // Consulta 9
	}

	function consulta_10(uint _txId) consulta public {
		// (Con fondos, con transacciones) ---executeTransaction--> (Sin fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		executeTransaction(_txId);
		assert(!(address(this).balance == 0 && transactions.length > 0));  // Consulta 10
	}

	function consulta_11(uint _txId) consulta public {
		// (Con fondos, con transacciones) ---executeTransaction--> (Con fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		executeTransaction(_txId);
		assert(!(address(this).balance > 0 && transactions.length > 0));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (Con fondos, con transacciones) ---withdraw--> (Sin fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		withdraw();
		assert(!(address(this).balance == 0 && transactions.length == 0));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (Con fondos, con transacciones) ---withdraw--> (Con fondos, sin transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		withdraw();
		assert(!(address(this).balance > 0 && transactions.length == 0));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Con fondos, con transacciones) ---withdraw--> (Sin fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		withdraw();
		assert(!(address(this).balance == 0 && transactions.length > 0));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Con fondos, con transacciones) ---withdraw--> (Con fondos, con transacciones)
		require(address(this).balance > 0 && transactions.length > 0);
		withdraw();
		assert(!(address(this).balance > 0 && transactions.length > 0));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
