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
		// (Hubo exito) ---Donate--> (Recaudando)
		require(max_block < block_number && goal <= address(this).balance);
		Donate();
		assert(!(max_block >= block_number));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (Hubo exito) ---GetFunds--> (Recaudando)
		require(max_block < block_number && goal <= address(this).balance);
		GetFunds();
		assert(!(max_block >= block_number));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (Hubo exito) ---Claim--> (Recaudando)
		require(max_block < block_number && goal <= address(this).balance);
		Claim();
		assert(!(max_block >= block_number));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo) consulta public {
		// (Hubo exito) ---_tiempo_--> (Recaudando)
		require(max_block < block_number && goal <= address(this).balance);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(max_block >= block_number));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (Hubo exito) ---Donate--> (Hubo exito)
		require(max_block < block_number && goal <= address(this).balance);
		Donate();
		assert(!(max_block < block_number && goal <= address(this).balance));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (Hubo exito) ---GetFunds--> (Hubo exito)
		require(max_block < block_number && goal <= address(this).balance);
		GetFunds();
		assert(!(max_block < block_number && goal <= address(this).balance));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (Hubo exito) ---Claim--> (Hubo exito)
		require(max_block < block_number && goal <= address(this).balance);
		Claim();
		assert(!(max_block < block_number && goal <= address(this).balance));  // Consulta 6
	}

	function consulta_7(uint avance_numero, uint avance_tiempo) consulta public {
		// (Hubo exito) ---_tiempo_--> (Hubo exito)
		require(max_block < block_number && goal <= address(this).balance);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(max_block < block_number && goal <= address(this).balance));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Hubo exito) ---Donate--> (Reembolsos)
		require(max_block < block_number && goal <= address(this).balance);
		Donate();
		assert(!(max_block < block_number && goal > address(this).balance));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Hubo exito) ---GetFunds--> (Reembolsos)
		require(max_block < block_number && goal <= address(this).balance);
		GetFunds();
		assert(!(max_block < block_number && goal > address(this).balance));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Hubo exito) ---Claim--> (Reembolsos)
		require(max_block < block_number && goal <= address(this).balance);
		Claim();
		assert(!(max_block < block_number && goal > address(this).balance));  // Consulta 10
	}

	function consulta_11(uint avance_numero, uint avance_tiempo) consulta public {
		// (Hubo exito) ---_tiempo_--> (Reembolsos)
		require(max_block < block_number && goal <= address(this).balance);
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(max_block < block_number && goal > address(this).balance));  // Consulta 11
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
