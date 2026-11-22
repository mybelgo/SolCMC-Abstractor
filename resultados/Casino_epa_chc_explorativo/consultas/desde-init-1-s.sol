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

	function consulta_0() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (init) ---_constructor_--> (addToPot()-decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-decideBet(secretNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (init) ---_constructor_--> (decideBet(secretNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-decideBet(secretNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (init) ---_constructor_--> (addToPot()-decideBet(secretNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-decideBet(secretNumber))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (init) ---_constructor_--> (addToPot()-decideBet(secretNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (init) ---_constructor_--> (addToPot()-placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (init) ---_constructor_--> (decideBet(secretNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-decideBet(secretNumber))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (init) ---_constructor_--> (decideBet(secretNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (init) ---_constructor_--> (placeBet(_guess)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED)))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber)-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (init) ---_constructor_--> (addToPot()-decideBet(secretNumber))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (init) ---_constructor_--> (addToPot()-placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (init) ---_constructor_--> (addToPot()-createGame(_hashedNumber))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state == State.IDLE)) && (state == State.IDLE)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (init) ---_constructor_--> (addToPot()-removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((true || true) && (((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (init) ---_constructor_--> (decideBet(secretNumber))
		require(!construido);
		_constructor_();
		assert(!((((state == State.BET_PLACED)) && (state == State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (init) ---_constructor_--> (placeBet(_guess))
		require(!construido);
		_constructor_();
		assert(!((((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (init) ---_constructor_--> (createGame(_hashedNumber))
		require(!construido);
		_constructor_();
		assert(!((((state == State.IDLE)) && (state == State.IDLE)) && (!(true || true)) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (init) ---_constructor_--> (removeFromPot(amount))
		require(!construido);
		_constructor_();
		assert(!((((state != State.BET_PLACED)) && (state != State.BET_PLACED)) && (!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE)))));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (init) ---_constructor_--> (addToPot())
		require(!construido);
		_constructor_();
		assert(!((true || true) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_();
		assert(!((!(true || true)) && (!(((state == State.IDLE)) && (state == State.IDLE))) && (!(((state == State.BET_PLACED)) && (state == State.BET_PLACED))) && (!(((state == State.GAME_AVAILABLE)) && (state == State.GAME_AVAILABLE))) && (!(((state != State.BET_PLACED)) && (state != State.BET_PLACED)))));  // Consulta 31
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
