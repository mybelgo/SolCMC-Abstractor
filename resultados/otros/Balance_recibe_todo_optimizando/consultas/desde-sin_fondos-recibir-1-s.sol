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

	function consulta_0() consulta public balancear {
		// (sin_fondos-recibir) ---sin_fondos--> (sin_fondos-recibir)
		require(((balance_propio == 0)) && (true || true) && (!((balance_propio > 0))));
		sin_fondos();
		assert(!(((balance_propio == 0)) && (true || true) && (!((balance_propio > 0)))));  // Consulta 0
	}

	function consulta_1() consulta public payable balancear {
		// (sin_fondos-recibir) ---recibir--> (sin_fondos-recibir)
		require(((balance_propio == 0)) && (true || true) && (!((balance_propio > 0))));
		recibir();
		assert(!(((balance_propio == 0)) && (true || true) && (!((balance_propio > 0)))));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
