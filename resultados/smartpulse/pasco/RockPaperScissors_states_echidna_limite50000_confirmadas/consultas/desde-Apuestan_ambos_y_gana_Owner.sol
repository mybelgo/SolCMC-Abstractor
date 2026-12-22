contract RockPaperScissors {
    address payable player1;
    address payable player2;
    address payable owner;

    int p1Choice;
    int p2Choice;
    //mapping(uint => mapping(uint => uint)) payoffMatrix;
    uint[3][3] public  payoffMatrix;

    function _constructor_(address payable _player1, address payable _player2, address payable _owner) el_constructor public {
		p1Choice = -1;
		p2Choice = -1;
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

    function choicePlayer1(int choice) fue_construido  public {
        if(msg.sender == player1) {
            if(p1Choice == -1 && choice >= 0 && choice <= 2) {
                p1Choice = choice;
            }
            else {
                revert();
            }
        }
        else {
            revert();
        }
    }

    function choicePlayer2(int choice) fue_construido  public {
        if(msg.sender == player2) {
            if(p2Choice == -1 && choice >= 0 && choice <= 2) {
                p2Choice = choice;
            }
            else {
                revert();
            }
        }
        else {
            revert();
        }
    }

    function determineWinner() fue_construido  public {
        if(p1Choice != -1 && p2Choice != -1) {
            uint winner = payoffMatrix[uint(p1Choice)][uint(p2Choice)];
            if(winner == 1) {
                //player1.transfer(address(this).balance);
            }
            else if(winner == 2) {
                //player2.transfer(address(this).balance);
            }
            else {
                //owner.transfer(address(this).balance);
            }
        }
        else {
            revert();
        }
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Sin apuestas)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice == -1 && p2Choice == -1));  // Consulta 0
	}

	function consulta_1(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Solo apuesta 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice != -1 && p2Choice == -1));  // Consulta 1
	}

	function consulta_2(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Solo apuesta 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice == -1 && p2Choice != -1));  // Consulta 2
	}

	function consulta_3(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Apuestan ambos y gana 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1));  // Consulta 3
	}

	function consulta_4(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Apuestan ambos y gana 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2));  // Consulta 4
	}

	function consulta_5(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (Apuestan ambos y gana Owner)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0));  // Consulta 5
	}

	function consulta_6(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer1--> (complemento)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer1(choice);
		assert(!(0 + ((p1Choice == -1 && p2Choice == -1)?1:0) + ((p1Choice != -1 && p2Choice == -1)?1:0) + ((p1Choice == -1 && p2Choice != -1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0)?1:0) == 0));  // Consulta 6
	}

	function consulta_7(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Sin apuestas)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice == -1 && p2Choice == -1));  // Consulta 7
	}

	function consulta_8(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Solo apuesta 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice != -1 && p2Choice == -1));  // Consulta 8
	}

	function consulta_9(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Solo apuesta 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice == -1 && p2Choice != -1));  // Consulta 9
	}

	function consulta_10(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Apuestan ambos y gana 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1));  // Consulta 10
	}

	function consulta_11(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Apuestan ambos y gana 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2));  // Consulta 11
	}

	function consulta_12(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (Apuestan ambos y gana Owner)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0));  // Consulta 12
	}

	function consulta_13(int choice) consulta public {
		// (Apuestan ambos y gana Owner) ---choicePlayer2--> (complemento)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		choicePlayer2(choice);
		assert(!(0 + ((p1Choice == -1 && p2Choice == -1)?1:0) + ((p1Choice != -1 && p2Choice == -1)?1:0) + ((p1Choice == -1 && p2Choice != -1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0)?1:0) == 0));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Sin apuestas)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice == -1 && p2Choice == -1));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Solo apuesta 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice != -1 && p2Choice == -1));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Solo apuesta 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice == -1 && p2Choice != -1));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Apuestan ambos y gana 1)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Apuestan ambos y gana 2)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (Apuestan ambos y gana Owner)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (Apuestan ambos y gana Owner) ---determineWinner--> (complemento)
		require(p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0);
		determineWinner();
		assert(!(0 + ((p1Choice == -1 && p2Choice == -1)?1:0) + ((p1Choice != -1 && p2Choice == -1)?1:0) + ((p1Choice == -1 && p2Choice != -1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 1)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 2)?1:0) + ((p1Choice != -1 && p2Choice != -1 && payoffMatrix[uint(p1Choice)][uint(p2Choice)] == 0)?1:0) == 0));  // Consulta 20
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
