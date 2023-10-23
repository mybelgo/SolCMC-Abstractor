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

	function consulta_0(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!((!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 0
	}

	function consulta_1(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Donate)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block >= block_number)) && (!((max_block < block_number) && (goal <= address(this).balance))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 1
	}

	function consulta_2(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (GetFunds)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 2
	}

	function consulta_3(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Claim)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number))) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 3
	}

	function consulta_4(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Donate,GetFunds)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && (!((max_block < block_number) && (goal > address(this).balance) && (!funded)))));  // Consulta 4
	}

	function consulta_5(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Donate,Claim)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block < block_number) && (goal <= address(this).balance)))));  // Consulta 5
	}

	function consulta_6(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (GetFunds,Claim)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded)) && (!((max_block >= block_number)))));  // Consulta 6
	}

	function consulta_7(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Donate,GetFunds,Claim)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(((max_block >= block_number)) && ((max_block < block_number) && (goal <= address(this).balance)) && ((max_block < block_number) && (goal > address(this).balance) && (!funded))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
