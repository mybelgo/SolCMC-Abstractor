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

	function consulta_0(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Claim()-Donate()-GetFunds())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance))))));  // Consulta 0
	}

	function consulta_1(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Claim()-GetFunds())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block >= blockNumber)))))));  // Consulta 1
	}

	function consulta_2(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Claim()-Donate())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && ((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Donate()-GetFunds())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block >= blockNumber)))) && ((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))))));  // Consulta 3
	}

	function consulta_4(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Claim())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && !funded && goal > balance && countBackers > 0)))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (GetFunds())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block < blockNumber && goal <= balance)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber)))))));  // Consulta 5
	}

	function consulta_6(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> (Donate())
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((((max_block >= blockNumber)))) && (!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 6
	}

	function consulta_7(uint avance_numero, uint avance_tiempo) consulta public {
		// () ---_tiempo_--> ()
		require((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance))))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((((max_block < blockNumber && !funded && goal > balance && countBackers > 0))))) && (!((((max_block >= blockNumber))))) && (!((((max_block < blockNumber && goal <= balance)))))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
