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

	function consulta_0() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!(((balance > 0)) && (balance > 0)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!true)));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!true)));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim()-Donate())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!((((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Claim())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> (Donate())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (dummy_balanceGTZero()-t()) ---dummy_balanceGTZero--> ()
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		dummy_balanceGTZero();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!(((balance > 0)) && (balance > 0)))));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!true)));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (GetFunds()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!true)));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (dummy_balanceGTZero()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (GetFunds()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (GetFunds()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim()-Donate())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate()-GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (t())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (dummy_balanceGTZero())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!((((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Claim())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (GetFunds())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> (Donate())
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (dummy_balanceGTZero()-t()) ---t--> ()
		require((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))));
		t();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 63
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
