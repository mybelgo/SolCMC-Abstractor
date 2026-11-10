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

	function consulta_0(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (join0 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0)));  // Consulta 0
	}

	function consulta_1(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (join1 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1)));  // Consulta 1
	}

	function consulta_2(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (redeem0_nojoin1 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join)));  // Consulta 2
	}

	function consulta_3(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (reveal0 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0)));  // Consulta 3
	}

	function consulta_4(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (redeem1_noreveal0 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal)));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (reveal1 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)));  // Consulta 5
	}

	function consulta_6(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (redeem0_noreveal1 habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)));  // Consulta 6
	}

	function consulta_7(uint avance_numero, uint avance_tiempo, string memory s, bytes32 h) consulta public {
		// (redeem0_noreveal1()-reveal1(s)) ---_tiempo_--> (win habilitada)
		require((((status == Status.Reveal1 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1 && block_number > end_reveal)) && (((status == Status.Reveal1) && (end_reveal == end_join + 1000)) && (status==Status.Reveal1)) && (!(((status == Status.Join0) && (end_reveal == end_join + 1000)) && (status==Status.Join0))) && (!(((status == Status.Join1) && (end_reveal == end_join + 1000)) && (status==Status.Join1))) && (!(((status == Status.Join1 && block_number > end_join) && (end_reveal == end_join + 1000)) && (status==Status.Join1 && block_number > end_join))) && (!(((status == Status.Reveal0 && block_number > end_reveal) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0 && block_number > end_reveal))) && (!(((status == Status.Reveal0) && (end_reveal == end_join + 1000)) && (status==Status.Reveal0))) && (!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win))));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!(((status == Status.Win) && (end_reveal == end_join + 1000)) && (status==Status.Win)));  // Consulta 7
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
