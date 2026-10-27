// https://github.com/blockchain-unica/rosetta-smart-contracts/blob/main/contracts/simple_wallet/ethereum/solidity/simple_wallet.sol 

// SPDX-License-Identifier: MIT
// Adapted from https://solidity-by-example.org/app/multi-sig-wallet/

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
	modifier el_constructor { require(!construido); construido = true; delete transactions; delete owner; _; }

	function consulta_0(address _to, uint _value, bytes memory _data, uint _txId) consulta public payable {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---deposit--> (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		deposit();
		assert(!((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true)))));  // Consulta 0
	}

	function consulta_1(address _to, uint _value, bytes memory _data, uint _txId, address _to_destino, uint _value_destino, bytes memory _data_destino) consulta public {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---createTransaction--> (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		createTransaction(_to, _value, _data);
		assert(!((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true)))));  // Consulta 1
	}

	function consulta_2(uint _txId, address _to, uint _value, bytes memory _data, uint _txId_destino) consulta public {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---executeTransaction--> (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		executeTransaction(_txId);
		assert(!((((true))) && (((true))) && (((_txId_destino < transactions.length && !transactions[_txId_destino].executed && transactions[_txId_destino].value < address(this).balance)) && (_txId_destino < transactions.length) && (!transactions[_txId_destino].executed)) && (((true)))));  // Consulta 2
	}

	function consulta_3(uint _txId, address _to, uint _value, bytes memory _data, uint _txId_destino) consulta public {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---executeTransaction--> (createTransaction(_to, _value, _data)-deposit()-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		executeTransaction(_txId);
		assert(!((((true))) && (((true))) && (((true))) && (!(((_txId_destino < transactions.length && !transactions[_txId_destino].executed && transactions[_txId_destino].value < address(this).balance)) && (_txId_destino < transactions.length) && (!transactions[_txId_destino].executed)))));  // Consulta 3
	}

	function consulta_4(address _to, uint _value, bytes memory _data, uint _txId) consulta public {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---withdraw--> (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		withdraw();
		assert(!((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true)))));  // Consulta 4
	}

	function consulta_5(address _to, uint _value, bytes memory _data, uint _txId) consulta public {
		// (createTransaction(_to, _value, _data)-deposit()-executeTransaction(_txId)-withdraw()) ---withdraw--> (createTransaction(_to, _value, _data)-deposit()-withdraw())
		require((((true))) && (((true))) && (((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)) && (((true))));
		withdraw();
		assert(!((((true))) && (((true))) && (((true))) && (!(((_txId < transactions.length && !transactions[_txId].executed && transactions[_txId].value < address(this).balance)) && (_txId < transactions.length) && (!transactions[_txId].executed)))));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
