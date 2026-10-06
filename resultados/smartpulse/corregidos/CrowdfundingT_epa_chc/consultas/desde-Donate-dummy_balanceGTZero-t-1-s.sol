// https://github.com/j-godoy/PASCo/blob/main/Contracts/CrowdfundingT_BaseBalanceFix.sol

contract CrowdfundingBase {
    address payable owner;
    uint max_block;
    uint goal;
    uint blockNumber;
    
    mapping ( address => uint ) backers;
    uint countBackers;
    bool funded;
    uint balance;

    function _constructor_( address payable _owner , uint _max_block , uint _goal, uint _blockNumber) el_constructor public {
		countBackers = 0;
		funded = false;
		balance = 0;
        owner = _owner;
        max_block = _max_block;
        goal = _goal;
        balance = 0;
        blockNumber = _blockNumber;
    }

    function Donate () fue_construido  public payable {
        require ( max_block >= blockNumber);
        require ( backers [msg.sender] == 0);
        backers [msg.sender] = msg.value;
        if (msg.value > 0) {
            countBackers += 1;
            balance = balance + msg.value;
        }
    }

    function GetFunds () fue_construido  public {
        require (max_block < blockNumber);
        require (msg.sender == owner);
        require (goal <= balance);
        // owner.call.value(balance)("");
        funded = true;
        balance = 0;
    }

    function Claim () fue_construido  public {
        require (max_block < blockNumber);
        require (backers[msg.sender] > 0 && !funded);
        require (goal > balance);
        require (countBackers > 0);
        uint val = backers[msg.sender];
        // msg.sender.call.value(val)("");
        backers[msg.sender] = 0;
        countBackers -= 1;
        balance = balance - val;
    }


    function dummy_balanceGTZero() fue_construido  public {
        require(balance > 0);
    }

    function t() fue_construido  public {
        blockNumber = blockNumber + 1;
    }

 
	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(address _direccionTestigo) consulta public payable {
		// (Donate()-dummy_balanceGTZero()-t()) ---Donate--> (Donate()-dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		Donate();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 0
	}

	function consulta_1(address _direccionTestigo) consulta public payable {
		// (Donate()-dummy_balanceGTZero()-t()) ---Donate--> (dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		Donate();
		assert(!((((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 1
	}

	function consulta_2(address _direccionTestigo) consulta public payable {
		// (Donate()-dummy_balanceGTZero()-t()) ---Donate--> (Donate()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		Donate();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 2
	}

	function consulta_3(address _direccionTestigo) consulta public payable {
		// (Donate()-dummy_balanceGTZero()-t()) ---Donate--> (t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		Donate();
		assert(!((((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 3
	}

	function consulta_4(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 4
	}

	function consulta_5(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!((((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 5
	}

	function consulta_6(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---t--> (Claim()-dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 6
	}

	function consulta_7(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---t--> (GetFunds()-dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0)))));  // Consulta 7
	}

	function consulta_8(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---t--> (Donate()-dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 8
	}

	function consulta_9(address _direccionTestigo) consulta public {
		// (Donate()-dummy_balanceGTZero()-t()) ---t--> (dummy_balanceGTZero()-t())
		require(((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [msg.sender] == 0)) && (((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[msg.sender] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (msg.sender == owner) && (goal <= balance))));
		t();
		assert(!((((balance > 0)) && (balance > 0)) && (((true))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (backers[_direccionTestigo] > 0 && !funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber) && (backers [_direccionTestigo] == 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (_direccionTestigo == owner) && (goal <= balance)))));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
