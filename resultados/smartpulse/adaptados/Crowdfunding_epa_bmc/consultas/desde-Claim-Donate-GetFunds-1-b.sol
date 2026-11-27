pragma solidity 0.8.23;

contract Crowdfunding {
    address payable owner;
    uint max_block;
    uint goal;

    mapping(address => uint) backers;
    bool funded;

    function _constructor_(address payable _owner, uint _max_block, uint _goal) el_constructor public {
		funded = false;
        owner = _owner;
        max_block = _max_block;
        goal = _goal;
    }

    function Donate() fue_construido  public payable {
        if(max_block <= block_number) {
            revert();
        }
        else {
            if(backers[msg.sender] == 0) {
                backers[msg.sender] = msg.value;
            }
            else {
                revert();
            }
        }
    }

    function GetFunds() fue_construido  public {
        if(max_block < block_number && msg.sender == owner) {
            if(goal <= address(this).balance) {
                funded = true;
                owner.transfer(address(this).balance);
            }
            else {
                revert();
            }
        }
        else {
            revert();
        }
    }

    function Claim() fue_construido  public {
        if(block_number <= max_block) {
            revert();
        }
        else {
            if(backers[msg.sender] == 0 || funded || goal <= address(this).balance) {
                revert();
            }
            else {
                uint val = backers[msg.sender];
                backers[msg.sender] = 0;
                payable(msg.sender).transfer(val);
            }
        }
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete owner; delete max_block; delete goal; delete funded; delete block_number; delete block_timestamp; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Claim()-Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance))))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Claim()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Claim()-Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Claim())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber)))))));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> (Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!(((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (Claim()-Donate()-GetFunds()) ---Donate--> ()
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Donate();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Claim()-Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance))))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Claim()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block >= blockNumber)))))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Claim()-Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Claim())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber)))))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> (Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!(((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Claim()-Donate()-GetFunds()) ---GetFunds--> ()
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		GetFunds();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Claim()-Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance))))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Claim()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block >= blockNumber)))))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Claim()-Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Claim())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber)))))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> (Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!(((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (Claim()-Donate()-GetFunds()) ---Claim--> ()
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		Claim();
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 23
	}

	function consulta_24(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Claim()-Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance))))));  // Consulta 24
	}

	function consulta_25(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Claim()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block >= blockNumber)))))));  // Consulta 25
	}

	function consulta_26(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Claim()-Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 26
	}

	function consulta_27(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Donate()-GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))))));  // Consulta 27
	}

	function consulta_28(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Claim())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 28
	}

	function consulta_29(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (GetFunds())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber)))))));  // Consulta 29
	}

	function consulta_30(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> (Donate())
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 30
	}

	function consulta_31(uint avance_numero, uint avance_tiempo) consulta public {
		// (Claim()-Donate()-GetFunds()) ---_tiempo_--> ()
		require(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
