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
		// (t()) ---t--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (t()) ---t--> (Claim()-GetFunds()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (t()) ---t--> (Claim()-Donate()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (t()) ---t--> (Donate()-GetFunds()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (t()) ---t--> (Claim()-Donate()-GetFunds()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!(((balance > 0)) && (balance > 0)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (t()) ---t--> (Claim()-Donate()-GetFunds()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!true)));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (t()) ---t--> (Claim()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (t()) ---t--> (GetFunds()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (t()) ---t--> (Claim()-GetFunds()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (t()) ---t--> (Claim()-GetFunds()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (t()) ---t--> (Donate()-dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (t()) ---t--> (Claim()-Donate()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (t()) ---t--> (Claim()-Donate()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (t()) ---t--> (Donate()-GetFunds()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (t()) ---t--> (Donate()-GetFunds()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!true)));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (t()) ---t--> (Claim()-Donate()-GetFunds())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (t()) ---t--> (dummy_balanceGTZero()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!((((balance > 0)) && (balance > 0)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (t()) ---t--> (Claim()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && true && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (t()) ---t--> (Claim()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (((balance > 0)) && (balance > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (t()) ---t--> (GetFunds()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (t()) ---t--> (GetFunds()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!true)));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (t()) ---t--> (Claim()-GetFunds())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (t()) ---t--> (Donate()-t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (t()) ---t--> (Donate()-dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (t()) ---t--> (Claim()-Donate())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && ((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (t()) ---t--> (Donate()-GetFunds())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && ((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (t()) ---t--> (t())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0)))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (t()) ---t--> (dummy_balanceGTZero())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!((((balance > 0)) && (balance > 0)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!true)));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (t()) ---t--> (Claim())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0)) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (t()) ---t--> (GetFunds())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (t()) ---t--> (Donate())
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!(((((max_block >= blockNumber))) && (max_block >= blockNumber)) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (t()) ---t--> ()
		require(true && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))));
		t();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))) && (max_block < blockNumber) && (!funded) && (goal > balance) && (countBackers > 0))) && (!((((max_block >= blockNumber))) && (max_block >= blockNumber))) && (!((((max_block < blockNumber && goal <= balance))) && (max_block < blockNumber) && (goal <= balance))) && (!(((balance > 0)) && (balance > 0))) && (!true)));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
