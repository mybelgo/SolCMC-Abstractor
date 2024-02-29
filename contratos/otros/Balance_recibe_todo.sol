contract Balance {
	function con_fondos() public {
		require(address(this).balance > 0);
	}
	
	function sin_fondos() public {
		require(address(this).balance == 0);
	}
	
	function recibir() public payable {
		//if (msg.value == 0) { revert(); }
		//if (msg.value != 0) { revert(); }
	}
}

