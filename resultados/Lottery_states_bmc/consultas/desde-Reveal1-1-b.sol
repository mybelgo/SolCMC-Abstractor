// https://github.com/blockchain-unica/rosetta-smart-contracts/blob/main/contracts/lottery/ethereum/solidity/Lottery.sol

// SPDX-License-Identifier: GPL-3.0-only
pragma solidity >= 0.8.2;

contract Lottery {
    address public owner;

    address payable player0;
    address payable player1; 
    address payable winner;

    bytes32 hash0;
    bytes32 hash1;

    string secret0;
    string secret1;

    uint256 bet_amount;

    enum Status {
        Join0,
        Join1,
        Commit0,
        Commit1,
	    Reveal0,
	    Reveal1,
	    Win,
        End
    }

    uint end_join;
    uint end_reveal;
    
    Status public status;
    
    function _constructor_() el_constructor public {
        owner = msg.sender;
	    status = Status.Join0;
	    end_join = block_number + 1000;
	    end_reveal = end_join + 1000;	
    }

    function join0(bytes32 h) fue_construido  payable public {
        require (status==Status.Join0 && msg.value > .01 ether);

        player0 = payable(msg.sender);
        hash0 = h;
	    status = Status.Join1;
        bet_amount = msg.value;
    }

    function join1(bytes32 h) fue_construido  payable public {
        require (status==Status.Join1 && msg.value == bet_amount);
        if (h == hash0) revert();

        player1 = payable(msg.sender);
        hash1 = h;	
    	status = Status.Reveal0;
    }

    function redeem0_nojoin1() fue_construido  public {
	require (status==Status.Join1 && block_number > end_join);

        player0.transfer(address(this).balance);
	status = Status.End;
    } 
    
    function reveal0(string memory s) fue_construido  public {
        require (status==Status.Reveal0 && msg.sender==player0);
        if (keccak256(abi.encodePacked(s)) != hash0) revert();

        secret0 = s;
	status = Status.Reveal1;
    }

    function redeem1_noreveal0() fue_construido  public {
	require (status==Status.Reveal0 && block_number > end_reveal);

        player1.transfer(address(this).balance);
	status = Status.End;
    } 
    
    function reveal1(string memory s) fue_construido  public {
        require (status==Status.Reveal1 && msg.sender==player1);
        if (keccak256(abi.encodePacked(s)) != hash1) revert();

        secret1 = s;
	status = Status.Win;
    }

    function redeem0_noreveal1() fue_construido  public {
	require (status==Status.Reveal1 && block_number > end_reveal);

        player0.transfer(address(this).balance);
	status = Status.End;
    } 
    
    function win() fue_construido  public {
        require (status==Status.Win);
	
        uint256 l0 = bytes(secret0).length;
        uint256 l1 = bytes(secret1).length;

        if ((l0+l1) % 2 == 0)  winner = player0;
        else winner = player1;

        winner.transfer(address(this).balance);
	status = Status.End;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete owner; delete player0; delete player1; delete winner; delete hash0; delete hash1; delete secret0; delete secret1; delete bet_amount; delete end_join; delete end_reveal; delete status; delete block_number; delete block_timestamp; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Join0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Join0) && (end_reveal == end_join + 1000)));  // Consulta 0
	}

	function consulta_1(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Join1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Join1) && (end_reveal == end_join + 1000)));  // Consulta 1
	}

	function consulta_2(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Commit0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Commit0) && (end_reveal == end_join + 1000)));  // Consulta 2
	}

	function consulta_3(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Commit1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Commit1) && (end_reveal == end_join + 1000)));  // Consulta 3
	}

	function consulta_4(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Reveal0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Reveal0) && (end_reveal == end_join + 1000)));  // Consulta 4
	}

	function consulta_5(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Reveal1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Reveal1) && (end_reveal == end_join + 1000)));  // Consulta 5
	}

	function consulta_6(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (Win)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.Win) && (end_reveal == end_join + 1000)));  // Consulta 6
	}

	function consulta_7(string memory s) consulta public {
		// (Reveal1) ---reveal1--> (End)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		reveal1(s);
		assert(!((status == Status.End) && (end_reveal == end_join + 1000)));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Join0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Join0) && (end_reveal == end_join + 1000)));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Join1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Join1) && (end_reveal == end_join + 1000)));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Commit0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Commit0) && (end_reveal == end_join + 1000)));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Commit1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Commit1) && (end_reveal == end_join + 1000)));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Reveal0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Reveal0) && (end_reveal == end_join + 1000)));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Reveal1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Reveal1) && (end_reveal == end_join + 1000)));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (Win)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.Win) && (end_reveal == end_join + 1000)));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (Reveal1) ---redeem0_noreveal1--> (End)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		redeem0_noreveal1();
		assert(!((status == Status.End) && (end_reveal == end_join + 1000)));  // Consulta 15
	}

	function consulta_16(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Join0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Join0) && (end_reveal == end_join + 1000)));  // Consulta 16
	}

	function consulta_17(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Join1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Join1) && (end_reveal == end_join + 1000)));  // Consulta 17
	}

	function consulta_18(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Commit0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Commit0) && (end_reveal == end_join + 1000)));  // Consulta 18
	}

	function consulta_19(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Commit1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Commit1) && (end_reveal == end_join + 1000)));  // Consulta 19
	}

	function consulta_20(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Reveal0)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Reveal0) && (end_reveal == end_join + 1000)));  // Consulta 20
	}

	function consulta_21(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Reveal1)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Reveal1) && (end_reveal == end_join + 1000)));  // Consulta 21
	}

	function consulta_22(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (Win)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.Win) && (end_reveal == end_join + 1000)));  // Consulta 22
	}

	function consulta_23(uint avance_numero, uint avance_tiempo) consulta public {
		// (Reveal1) ---_tiempo_--> (End)
		require((status == Status.Reveal1) && (end_reveal == end_join + 1000));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((status == Status.End) && (end_reveal == end_join + 1000)));  // Consulta 23
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
