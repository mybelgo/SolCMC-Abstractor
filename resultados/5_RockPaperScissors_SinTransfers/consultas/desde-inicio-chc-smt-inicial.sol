
contract RockPaperScissors {
	address payable player1;
	address payable player2;
	address payable owner;

	uint p1Choice = 3;
	uint p2Choice = 3;
	mapping(uint => mapping(uint => uint)) payoffMatrix;

	function _constructor_(address payable _player1, address payable _player2, address payable _owner) el_constructor  public {
		player1 = _player1;
		player2 = _player2;
		owner = _owner;

		//Rock - 0
		//Paper - 1
		//Scissors - 2
		payoffMatrix[0][0] = 0;
		payoffMatrix[0][1] = 2;
		payoffMatrix[0][2] = 1;
		payoffMatrix[1][0] = 1;
		payoffMatrix[1][1] = 0;
		payoffMatrix[1][2] = 2;
		payoffMatrix[2][0] = 2;
		payoffMatrix[2][1] = 1;
		payoffMatrix[2][2] = 0;
	}

	function choicePlayer1(uint choice) no_constructor  public {
		require(p1Choice == 3);
		
		if (!(msg.sender == player1 && choice <= 2)) { revert(); }
		p1Choice = choice;
	}

	function choicePlayer2(uint choice) no_constructor  public {
		require(p2Choice == 3);
		
		if (!(msg.sender == player2 && choice <= 2)) { revert(); }
		p2Choice = choice;
	}

	function determineWinner() no_constructor  public {
		require(p1Choice != 3 && p2Choice != 3);
		
		uint winner = payoffMatrix[p1Choice][p2Choice];
		if (winner == 1) {
			//player1.transfer(address(this).balance);
		} else if (winner == 2) {
			//player2.transfer(address(this).balance);
		} else {
			//owner.transfer(address(this).balance);
		}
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

	function consulta_0(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> ()
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!((!((p1Choice == 3))) && (!((p2Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 0
	}

	function consulta_1(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer1)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p1Choice == 3)) && (!((p2Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 1
	}

	function consulta_2(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer2)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p2Choice == 3)) && (!((p1Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 2
	}

	function consulta_3(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (determineWinner)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3)))));  // Consulta 3
	}

	function consulta_4(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer1,choicePlayer2)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p1Choice == 3)) && ((p2Choice == 3)) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 4
	}

	function consulta_5(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer1,determineWinner)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p1Choice == 3)) && ((p1Choice != 3 && p2Choice != 3)) && (!((p2Choice == 3)))));  // Consulta 5
	}

	function consulta_6(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer2,determineWinner)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p2Choice == 3)) && ((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3)))));  // Consulta 6
	}

	function consulta_7(address payable _player1, address payable _player2, address payable _owner) consulta public {
		// (inicio) ---_constructor_--> (choicePlayer1,choicePlayer2,determineWinner)
		require(!construido);
		_constructor_(_player1, _player2, _owner);
		assert(!(((p1Choice == 3)) && ((p2Choice == 3)) && ((p1Choice != 3 && p2Choice != 3))));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
