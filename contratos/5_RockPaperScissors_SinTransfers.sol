
contract RockPaperScissors {
	address payable player1;
	address payable player2;
	address payable owner;

	uint p1Choice = 3;
	uint p2Choice = 3;
	mapping(uint => mapping(uint => uint)) payoffMatrix;

	constructor(address payable _player1, address payable _player2, address payable _owner) public {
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

	function choicePlayer1(uint choice) public {
		require(p1Choice == 3);
		
		if (!(msg.sender == player1 && choice <= 2)) { revert(); }
		p1Choice = choice;
	}

	function choicePlayer2(uint choice) public {
		require(p2Choice == 3);
		
		if (!(msg.sender == player2 && choice <= 2)) { revert(); }
		p2Choice = choice;
	}

	function determineWinner() public {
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
}
