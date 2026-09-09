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
		// (Con transacciones) ---deposit--> (Sin transacciones)
		require(transactions.length > 0);
		deposit();
		assert(!(transactions.length == 0));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (Con transacciones) ---deposit--> (Con transacciones)
		require(transactions.length > 0);
		deposit();
		assert(!(transactions.length > 0));  // Consulta 1
	}

	function consulta_2(address _to, uint _value, bytes memory _data) consulta public {
		// (Con transacciones) ---createTransaction--> (Sin transacciones)
		require(transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(transactions.length == 0));  // Consulta 2
	}

	function consulta_3(address _to, uint _value, bytes memory _data) consulta public {
		// (Con transacciones) ---createTransaction--> (Con transacciones)
		require(transactions.length > 0);
		createTransaction(_to, _value, _data);
		assert(!(transactions.length > 0));  // Consulta 3
	}

	function consulta_4(uint _txId) consulta public {
		// (Con transacciones) ---executeTransaction--> (Sin transacciones)
		require(transactions.length > 0);
		executeTransaction(_txId);
		assert(!(transactions.length == 0));  // Consulta 4
	}

	function consulta_5(uint _txId) consulta public {
		// (Con transacciones) ---executeTransaction--> (Con transacciones)
		require(transactions.length > 0);
		executeTransaction(_txId);
		assert(!(transactions.length > 0));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Con transacciones) ---withdraw--> (Sin transacciones)
		require(transactions.length > 0);
		withdraw();
		assert(!(transactions.length == 0));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (Con transacciones) ---withdraw--> (Con transacciones)
		require(transactions.length > 0);
		withdraw();
		assert(!(transactions.length > 0));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
