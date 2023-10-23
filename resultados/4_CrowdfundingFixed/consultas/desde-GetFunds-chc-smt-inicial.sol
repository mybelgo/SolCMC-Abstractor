contract Crowdfunding {
	address payable owner;
	uint max_block;
	uint goal;
	mapping (address => uint) backers;
	bool funded = false;

	function _constructor_(address payable _owner, uint _max_block, uint _goal) el_constructor  public {
		owner = _owner;
		max_block = _max_block;
		goal = _goal;
	}
	
	function Donate() no_constructor  public payable {
		require(max_block >= block_number);
		
		if (backers[msg.sender] != 0) { revert(); }
		backers[msg.sender] = msg.value;
	}
	
	function GetFunds() no_constructor  public {
		require(max_block < block_number);
		require(goal <= address(this).balance);
		
		if (msg.sender != owner) { revert(); }
		funded = true;
		owner.transfer(address(this).balance);
	}
	
	function Claim() no_constructor  public {
		require(max_block < block_number);
		require(goal > address(this).balance);
		require(!funded);
		
		if (backers[msg.sender] == 0) { revert(); }
		uint val = backers[msg.sender];
		backers[msg.sender] = 0;
		payable(msg.sender).transfer(val);
	}

	bool construido = false;
	modifier no_constructor { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public {
		// (GetFunds) ---GetFunds--> ()
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!((!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 0
	}

	function consulta_1(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> ()
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (GetFunds) ---GetFunds--> (Donate)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block >= block_number)) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (Donate)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block >= block_number)) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (GetFunds) ---GetFunds--> (GetFunds)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (GetFunds)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (GetFunds) ---GetFunds--> (Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 6
	}

	function consulta_7(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (GetFunds) ---GetFunds--> (Donate,GetFunds)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 8
	}

	function consulta_9(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (Donate,GetFunds)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (GetFunds) ---GetFunds--> (Donate,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 10
	}

	function consulta_11(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (Donate,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (GetFunds) ---GetFunds--> (GetFunds,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number)))));  // Consulta 12
	}

	function consulta_13(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (GetFunds,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (GetFunds) ---GetFunds--> (Donate,GetFunds,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		GetFunds();
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded))));  // Consulta 14
	}

	function consulta_15(uint avance_numero, uint avance_tiempo) consulta public {
		// (GetFunds) ---_tiempo_--> (Donate,GetFunds,Claim)
		require(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded))));  // Consulta 15
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
