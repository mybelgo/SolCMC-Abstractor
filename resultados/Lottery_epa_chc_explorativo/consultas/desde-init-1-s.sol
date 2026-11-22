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
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		if (avance_numero == 0 || avance_tiempo == 0) { revert(); }
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win))));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0)))));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1)))));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)))));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1)))));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)))));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)))));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 23
	}

	function consulta_24() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 24
	}

	function consulta_25() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 25
	}

	function consulta_26() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 26
	}

	function consulta_27() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 27
	}

	function consulta_28() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 28
	}

	function consulta_29() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 29
	}

	function consulta_30() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 30
	}

	function consulta_31() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 31
	}

	function consulta_32() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 32
	}

	function consulta_33() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 33
	}

	function consulta_34() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 34
	}

	function consulta_35() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 35
	}

	function consulta_36() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 36
	}

	function consulta_37() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)))));  // Consulta 37
	}

	function consulta_38() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 38
	}

	function consulta_39() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 39
	}

	function consulta_40() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 40
	}

	function consulta_41() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 41
	}

	function consulta_42() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 42
	}

	function consulta_43() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 43
	}

	function consulta_44() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 44
	}

	function consulta_45() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 45
	}

	function consulta_46() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 46
	}

	function consulta_47() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 47
	}

	function consulta_48() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 48
	}

	function consulta_49() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 49
	}

	function consulta_50() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 50
	}

	function consulta_51() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 51
	}

	function consulta_52() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 52
	}

	function consulta_53() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 53
	}

	function consulta_54() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 54
	}

	function consulta_55() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 55
	}

	function consulta_56() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 56
	}

	function consulta_57() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 57
	}

	function consulta_58() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 58
	}

	function consulta_59() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 59
	}

	function consulta_60() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 60
	}

	function consulta_61() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 61
	}

	function consulta_62() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 62
	}

	function consulta_63() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 63
	}

	function consulta_64() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 64
	}

	function consulta_65() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 65
	}

	function consulta_66() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 66
	}

	function consulta_67() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 67
	}

	function consulta_68() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 68
	}

	function consulta_69() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 69
	}

	function consulta_70() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 70
	}

	function consulta_71() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 71
	}

	function consulta_72() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 72
	}

	function consulta_73() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 73
	}

	function consulta_74() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 74
	}

	function consulta_75() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 75
	}

	function consulta_76() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 76
	}

	function consulta_77() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 77
	}

	function consulta_78() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 78
	}

	function consulta_79() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 79
	}

	function consulta_80() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 80
	}

	function consulta_81() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 81
	}

	function consulta_82() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 82
	}

	function consulta_83() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 83
	}

	function consulta_84() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 84
	}

	function consulta_85() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 85
	}

	function consulta_86() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 86
	}

	function consulta_87() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 87
	}

	function consulta_88() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 88
	}

	function consulta_89() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 89
	}

	function consulta_90() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 90
	}

	function consulta_91() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 91
	}

	function consulta_92() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 92
	}

	function consulta_93() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 93
	}

	function consulta_94() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 94
	}

	function consulta_95() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 95
	}

	function consulta_96() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)))));  // Consulta 96
	}

	function consulta_97() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 97
	}

	function consulta_98() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 98
	}

	function consulta_99() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 99
	}

	function consulta_100() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 100
	}

	function consulta_101() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 101
	}

	function consulta_102() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 102
	}

	function consulta_103() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 103
	}

	function consulta_104() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 104
	}

	function consulta_105() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 105
	}

	function consulta_106() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 106
	}

	function consulta_107() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 107
	}

	function consulta_108() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 108
	}

	function consulta_109() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 109
	}

	function consulta_110() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 110
	}

	function consulta_111() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 111
	}

	function consulta_112() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 112
	}

	function consulta_113() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 113
	}

	function consulta_114() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 114
	}

	function consulta_115() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 115
	}

	function consulta_116() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 116
	}

	function consulta_117() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 117
	}

	function consulta_118() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 118
	}

	function consulta_119() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 119
	}

	function consulta_120() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 120
	}

	function consulta_121() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 121
	}

	function consulta_122() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 122
	}

	function consulta_123() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 123
	}

	function consulta_124() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 124
	}

	function consulta_125() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 125
	}

	function consulta_126() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 126
	}

	function consulta_127() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 127
	}

	function consulta_128() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 128
	}

	function consulta_129() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 129
	}

	function consulta_130() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 130
	}

	function consulta_131() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 131
	}

	function consulta_132() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 132
	}

	function consulta_133() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 133
	}

	function consulta_134() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 134
	}

	function consulta_135() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 135
	}

	function consulta_136() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 136
	}

	function consulta_137() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 137
	}

	function consulta_138() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 138
	}

	function consulta_139() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 139
	}

	function consulta_140() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 140
	}

	function consulta_141() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 141
	}

	function consulta_142() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 142
	}

	function consulta_143() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 143
	}

	function consulta_144() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 144
	}

	function consulta_145() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 145
	}

	function consulta_146() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 146
	}

	function consulta_147() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 147
	}

	function consulta_148() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 148
	}

	function consulta_149() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 149
	}

	function consulta_150() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 150
	}

	function consulta_151() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 151
	}

	function consulta_152() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 152
	}

	function consulta_153() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 153
	}

	function consulta_154() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 154
	}

	function consulta_155() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 155
	}

	function consulta_156() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 156
	}

	function consulta_157() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 157
	}

	function consulta_158() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 158
	}

	function consulta_159() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 159
	}

	function consulta_160() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 160
	}

	function consulta_161() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 161
	}

	function consulta_162() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 162
	}

	function consulta_163() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 163
	}

	function consulta_164() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 164
	}

	function consulta_165() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 165
	}

	function consulta_166() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 166
	}

	function consulta_167() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 167
	}

	function consulta_168() consulta public {
		// (init) ---_constructor_--> (reveal0(s)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)))));  // Consulta 168
	}

	function consulta_169() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 169
	}

	function consulta_170() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 170
	}

	function consulta_171() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 171
	}

	function consulta_172() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 172
	}

	function consulta_173() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 173
	}

	function consulta_174() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 174
	}

	function consulta_175() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 175
	}

	function consulta_176() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 176
	}

	function consulta_177() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 177
	}

	function consulta_178() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 178
	}

	function consulta_179() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 179
	}

	function consulta_180() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 180
	}

	function consulta_181() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 181
	}

	function consulta_182() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 182
	}

	function consulta_183() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 183
	}

	function consulta_184() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 184
	}

	function consulta_185() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 185
	}

	function consulta_186() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 186
	}

	function consulta_187() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 187
	}

	function consulta_188() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 188
	}

	function consulta_189() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 189
	}

	function consulta_190() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 190
	}

	function consulta_191() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 191
	}

	function consulta_192() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 192
	}

	function consulta_193() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 193
	}

	function consulta_194() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 194
	}

	function consulta_195() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 195
	}

	function consulta_196() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 196
	}

	function consulta_197() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 197
	}

	function consulta_198() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 198
	}

	function consulta_199() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 199
	}

	function consulta_200() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 200
	}

	function consulta_201() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 201
	}

	function consulta_202() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 202
	}

	function consulta_203() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 203
	}

	function consulta_204() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 204
	}

	function consulta_205() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 205
	}

	function consulta_206() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 206
	}

	function consulta_207() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 207
	}

	function consulta_208() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 208
	}

	function consulta_209() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 209
	}

	function consulta_210() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 210
	}

	function consulta_211() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 211
	}

	function consulta_212() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 212
	}

	function consulta_213() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 213
	}

	function consulta_214() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 214
	}

	function consulta_215() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 215
	}

	function consulta_216() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 216
	}

	function consulta_217() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 217
	}

	function consulta_218() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h)-redeem0_nojoin1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 218
	}

	function consulta_219() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 219
	}

	function consulta_220() consulta public {
		// (init) ---_constructor_--> (reveal1(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1)) && (status==Status.Reveal1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0)))));  // Consulta 220
	}

	function consulta_221() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 221
	}

	function consulta_222() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 222
	}

	function consulta_223() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 223
	}

	function consulta_224() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 224
	}

	function consulta_225() consulta public {
		// (init) ---_constructor_--> (reveal0(s)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 225
	}

	function consulta_226() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 226
	}

	function consulta_227() consulta public {
		// (init) ---_constructor_--> (reveal0(s)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0)) && (status==Status.Reveal0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 227
	}

	function consulta_228() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 228
	}

	function consulta_229() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 229
	}

	function consulta_230() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 230
	}

	function consulta_231() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 231
	}

	function consulta_232() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 232
	}

	function consulta_233() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1()-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 233
	}

	function consulta_234() consulta public {
		// (init) ---_constructor_--> (join1(h)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 234
	}

	function consulta_235() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 235
	}

	function consulta_236() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 236
	}

	function consulta_237() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 237
	}

	function consulta_238() consulta public {
		// (init) ---_constructor_--> (join1(h)-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 238
	}

	function consulta_239() consulta public {
		// (init) ---_constructor_--> (join1(h)-redeem0_nojoin1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 239
	}

	function consulta_240() consulta public {
		// (init) ---_constructor_--> (join0(h)-win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 240
	}

	function consulta_241() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 241
	}

	function consulta_242() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 242
	}

	function consulta_243() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 243
	}

	function consulta_244() consulta public {
		// (init) ---_constructor_--> (join0(h)-reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 244
	}

	function consulta_245() consulta public {
		// (init) ---_constructor_--> (join0(h)-redeem0_nojoin1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 245
	}

	function consulta_246() consulta public {
		// (init) ---_constructor_--> (join0(h)-join1(h))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (((status == Status.Join1)) && (status==Status.Join1)) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 246
	}

	function consulta_247() consulta public {
		// (init) ---_constructor_--> (win())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Win)) && (status==Status.Win)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1)))));  // Consulta 247
	}

	function consulta_248() consulta public {
		// (init) ---_constructor_--> (redeem0_noreveal1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 248
	}

	function consulta_249() consulta public {
		// (init) ---_constructor_--> (reveal1(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal1)) && (status==Status.Reveal1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 249
	}

	function consulta_250() consulta public {
		// (init) ---_constructor_--> (redeem1_noreveal0())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 250
	}

	function consulta_251() consulta public {
		// (init) ---_constructor_--> (reveal0(s))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Reveal0)) && (status==Status.Reveal0)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 251
	}

	function consulta_252() consulta public {
		// (init) ---_constructor_--> (redeem0_nojoin1())
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 252
	}

	function consulta_253() consulta public {
		// (init) ---_constructor_--> (join1(h))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join1)) && (status==Status.Join1)) && (!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 253
	}

	function consulta_254() consulta public {
		// (init) ---_constructor_--> (join0(h))
		require(!construido);
		_constructor_();
		assert(!((((status == Status.Join0)) && (status==Status.Join0)) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 254
	}

	function consulta_255() consulta public {
		// (init) ---_constructor_--> ()
		require(!construido);
		_constructor_();
		assert(!((!(((status == Status.Join0)) && (status==Status.Join0))) && (!(((status == Status.Join1)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal1 && block_number > end_reveal)) && (status==Status.Reveal1 && block_number > end_reveal))) && (!(((status == Status.Reveal0 && block_number > end_reveal)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0)) && (status==Status.Reveal0))) && (!(((status == Status.Reveal1)) && (status==Status.Reveal1))) && (!(((status == Status.Win)) && (status==Status.Win)))));  // Consulta 255
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
