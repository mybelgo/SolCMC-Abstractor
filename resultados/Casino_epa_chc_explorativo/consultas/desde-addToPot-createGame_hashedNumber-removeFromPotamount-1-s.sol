// https://verifythis.github.io/ltc/02casino/Casino.sol (VerifyThis LTC, Wolfgang Ahrendt / Gordon Pace; versión verificada de Jonas Schiffl)

pragma solidity >= 0.5.0;
/* This smart contract uses simplified Solidity syntax
   and does not compile as is. The original contract was
   written by Gordon Pace, and contained also a timeout
   as a counter measure against the operator not calling
   decideBet. The current simplified version was written
   by Wolfgang Ahrendt. It deliberately introduces
   security bugs. */

contract Casino {

    /// @notice invariant operator != player;

    address payable public operator;
    address payable public player;

    /// @notice invariant bet + pot == balance;

    uint public pot;
    uint bet;

    // The hashed number submitted by the operator
    bytes32 public hashedNumber;

    enum Coin { HEADS, TAILS }
    Coin guess;

    // The state of the contract
    enum State { IDLE, GAME_AVAILABLE, BET_PLACED }
    State private state;

    // Create a new casino
    /// @notice postcondition state == State.IDLE
    /// @notice postcondition operator == msg.sender
    function _constructor_() el_constructor public {
        operator = payable(msg.sender);
        state = State.IDLE;
        pot = 0;
        bet = 0;
    }

    // Add money to pot

    /// @notice postcondition pot == __verifier_old_uint(pot) + msg.value
    /// @notice modifies pot
    /// @notice modifies address(this).balance
    function addToPot() fue_construido  public payable {
        require (msg.sender == operator);
        pot = pot + msg.value;
    }


    // Remove money from pot

    /// @notice postcondition pot == __verifier_old_uint(pot) - amount
    /// @notice postcondition operator.balance == __verifier_old_uint(operator.balance) + amount
    /// @notice modifies pot
    /// @notice modifies address(this).balance
    /// @notice modifies operator.balance
    function removeFromPot(uint amount) fue_construido  public {
        // no active bet ongoing:
        require (state != State.BET_PLACED);
        require (msg.sender == operator);
        operator.transfer(amount);
        pot = pot - amount;
    }


    // Operator opens a bet
    /// @notice modifies hashedNumber
    /// @notice modifies state
    function createGame(bytes32 _hashedNumber) fue_construido  public {
        require (state == State.IDLE);
        require (msg.sender == operator);
        hashedNumber = _hashedNumber;
        state = State.GAME_AVAILABLE;
    }

    //caller syntax: contractaddress.placeBet(HEADS).value(1000 Wei)

    // Player places a bet
    /// @notice modifies bet
    /// @notice modifies player
    /// @notice modifies guess
    /// @notice modifies state
    /// @notice modifies address(this).balance
    function placeBet(Coin _guess) fue_construido  public payable {
        require (state == State.GAME_AVAILABLE);
        require (msg.sender != operator);
        require (msg.value <= pot);

        state = State.BET_PLACED;
        player = payable(msg.sender);

        bet = msg.value;
        guess = _guess;
    }


    /// @notice postcondition (pot == __verifier_old_uint(pot) - bet && player.balance == __verifier_old_uint(player.balance) + 2*bet) || pot == __verifier_old_uint(pot) + bet
    /// @notice postcondition bet == 0
    /// @notice modifies pot
    /// @notice modifies bet
    /// @notice modifies player.balance
    /// @notice modifies state
    function decideBet(uint secretNumber) fue_construido  public {
        require (state == State.BET_PLACED);
        require (msg.sender == operator);
        // left out so no undefined function call is needed
        /* require (hashedNumber == keccak265(abi.encode(secretNumber))); */

        Coin secret = (secretNumber % 2 == 0)? Coin.HEADS : Coin.TAILS;

        if (secret == guess) {
            // player wins, gets back twice her bet
            pot = pot - bet;
            player.transfer(2*bet);
            bet = 0;
        } else {
            // operator wins, bet transfered to pot
            pot = pot + bet;
            bet = 0;
        }

        state = State.IDLE;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED))));  // Consulta 0
	}

	function consulta_1() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true))));  // Consulta 1
	}

	function consulta_2() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 2
	}

	function consulta_3() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 3
	}

	function consulta_4() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 4
	}

	function consulta_5() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 5
	}

	function consulta_6() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 6
	}

	function consulta_7() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 7
	}

	function consulta_8() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 8
	}

	function consulta_9() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 9
	}

	function consulta_10() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 10
	}

	function consulta_11() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 11
	}

	function consulta_12() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 12
	}

	function consulta_13() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 13
	}

	function consulta_14() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 14
	}

	function consulta_15() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 15
	}

	function consulta_16() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 16
	}

	function consulta_17() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 17
	}

	function consulta_18() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 18
	}

	function consulta_19() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 19
	}

	function consulta_20() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 20
	}

	function consulta_21() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 21
	}

	function consulta_22() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 22
	}

	function consulta_23() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 23
	}

	function consulta_24() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 24
	}

	function consulta_25() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot()-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 25
	}

	function consulta_26() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 26
	}

	function consulta_27() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 27
	}

	function consulta_28() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 28
	}

	function consulta_29() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 29
	}

	function consulta_30() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> (addToPot())
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((true || true) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 30
	}

	function consulta_31() consulta public payable {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---addToPot--> ()
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		addToPot();
		assert(!((!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 31
	}

	function consulta_32(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED))));  // Consulta 32
	}

	function consulta_33(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true))));  // Consulta 33
	}

	function consulta_34(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 34
	}

	function consulta_35(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 35
	}

	function consulta_36(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 36
	}

	function consulta_37(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 37
	}

	function consulta_38(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 38
	}

	function consulta_39(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 39
	}

	function consulta_40(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 40
	}

	function consulta_41(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 41
	}

	function consulta_42(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 42
	}

	function consulta_43(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 43
	}

	function consulta_44(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 44
	}

	function consulta_45(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 45
	}

	function consulta_46(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 46
	}

	function consulta_47(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 47
	}

	function consulta_48(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 48
	}

	function consulta_49(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 49
	}

	function consulta_50(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 50
	}

	function consulta_51(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 51
	}

	function consulta_52(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 52
	}

	function consulta_53(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 53
	}

	function consulta_54(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 54
	}

	function consulta_55(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 55
	}

	function consulta_56(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 56
	}

	function consulta_57(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot()-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 57
	}

	function consulta_58(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 58
	}

	function consulta_59(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 59
	}

	function consulta_60(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 60
	}

	function consulta_61(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 61
	}

	function consulta_62(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> (addToPot())
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((true || true) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 62
	}

	function consulta_63(uint amount) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---removeFromPot--> ()
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		removeFromPot(amount);
		assert(!((!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 63
	}

	function consulta_64(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED))));  // Consulta 64
	}

	function consulta_65(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true))));  // Consulta 65
	}

	function consulta_66(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 66
	}

	function consulta_67(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 67
	}

	function consulta_68(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 68
	}

	function consulta_69(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 69
	}

	function consulta_70(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 70
	}

	function consulta_71(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 71
	}

	function consulta_72(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 72
	}

	function consulta_73(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 73
	}

	function consulta_74(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 74
	}

	function consulta_75(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 75
	}

	function consulta_76(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 76
	}

	function consulta_77(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 77
	}

	function consulta_78(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 78
	}

	function consulta_79(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 79
	}

	function consulta_80(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (decideBet(secretNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 80
	}

	function consulta_81(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 81
	}

	function consulta_82(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 82
	}

	function consulta_83(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (decideBet(secretNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 83
	}

	function consulta_84(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (placeBet(_guess)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 84
	}

	function consulta_85(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber)-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 85
	}

	function consulta_86(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 86
	}

	function consulta_87(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 87
	}

	function consulta_88(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 88
	}

	function consulta_89(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot()-removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 89
	}

	function consulta_90(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (decideBet(secretNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 90
	}

	function consulta_91(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (placeBet(_guess))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 91
	}

	function consulta_92(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (createGame(_hashedNumber))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 92
	}

	function consulta_93(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (removeFromPot(amount))
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 93
	}

	function consulta_94(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> (addToPot())
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((true || true) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 94
	}

	function consulta_95(bytes32 _hashedNumber) consulta public {
		// (addToPot()-createGame(_hashedNumber)-removeFromPot(amount)) ---createGame--> ()
		require((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))));
		createGame(_hashedNumber);
		assert(!((!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 95
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
