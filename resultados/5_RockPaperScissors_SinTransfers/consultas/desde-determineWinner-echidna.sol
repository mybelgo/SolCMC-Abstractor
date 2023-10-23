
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

	function consulta_0() consulta public {
		// (determineWinner) ---determineWinner--> ()
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		determineWinner();
		assert(!((!((p1Choice == 3))) && (!((p2Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (determineWinner) ---determineWinner--> (choicePlayer1)
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		determineWinner();
		assert(!(((p1Choice == 3)) && (!((p2Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (determineWinner) ---determineWinner--> (choicePlayer2)
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		determineWinner();
		assert(!(((p2Choice == 3)) && (!((p1Choice == 3))) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (determineWinner) ---determineWinner--> (determineWinner)
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		determineWinner();
		assert(!(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3)))));  // Consulta 3
	}

	function consulta_4(uint avance_numero, uint avance_tiempo) consulta public {
		// (determineWinner) ---_tiempo_--> (determineWinner)
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (determineWinner) ---determineWinner--> (choicePlayer1,choicePlayer2)
		require(((p1Choice != 3 && p2Choice != 3)) && (!((p1Choice == 3))) && (!((p2Choice == 3))));
		determineWinner();
		assert(!(((p1Choice == 3)) && ((p2Choice == 3)) && (!((p1Choice != 3 && p2Choice != 3)))));  // Consulta 5
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
