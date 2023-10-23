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
		// (inicio) ---_constructor_--> (Recaudando)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(max_block >= block_number));  // Consulta 0
	}

	function consulta_1(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Hubo exito)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(max_block < block_number && goal <= address(this).balance));  // Consulta 1
	}

	function consulta_2(address payable _owner, uint _max_block, uint _goal) consulta public {
		// (inicio) ---_constructor_--> (Reembolsos)
		require(!construido);
		_constructor_(_owner, _max_block, _goal);
		assert(!(max_block < block_number && goal > address(this).balance));  // Consulta 2
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
