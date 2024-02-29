contract Balance {
	function con_fondos() public {
		require(balance_propio > 0);
	}
	
	function sin_fondos() public {
		require(balance_propio == 0);
	}
	
	function recibir() public payable {
		//if (msg.value == 0) { revert(); }
		//if (msg.value != 0) { revert(); }
	}

	function _constructor_() el_constructor public {}

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	uint balance_propio;
	modifier balancear { balance_propio = address(this).balance; _; balance_propio = address(this).balance; }
}