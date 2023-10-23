contract HelloBlockchain {
	enum StateType { Request, Respond}
	StateType State;
	
	address public Requestor;
	address public Responder;

	string public RequestMessage;
	string public ResponseMessage;

	function _constructor_(string memory message) el_constructor  public {
		Requestor = msg.sender;
		RequestMessage = message;
		State = StateType.Request;
	}

	function SendRequest(string memory requestMessage) no_constructor  public {
		if (Requestor != msg.sender) { revert(); }
		RequestMessage = requestMessage;
		State = StateType.Request;
	}

	function SendResponse(string memory responseMessage) no_constructor  public {
		Responder = msg.sender;
		ResponseMessage = responseMessage;
		State = StateType.Respond;
	}

	bool construido = false;
	modifier no_constructor { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	uint block_number;
	uint block_timestamp;
	function _tiempo_(uint avance_numero, uint avance_tiempo) public {
		block_number += avance_numero;
		block_timestamp += avance_tiempo;
	}

	function consulta_0(string memory requestMessage) consulta public {
		// (SendRequest,SendResponse) ---SendRequest--> ()
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 0
	}

	function consulta_1(string memory responseMessage) consulta public {
		// (SendRequest,SendResponse) ---SendResponse--> ()
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 1
	}

	function consulta_2(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendRequest,SendResponse) ---_tiempo_--> ()
		require((true || true) && (true || true));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((!(true || true)) && (!(true || true))));  // Consulta 2
	}

	function consulta_3(string memory requestMessage) consulta public {
		// (SendRequest,SendResponse) ---SendRequest--> (SendRequest)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 3
	}

	function consulta_4(string memory responseMessage) consulta public {
		// (SendRequest,SendResponse) ---SendResponse--> (SendRequest)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 4
	}

	function consulta_5(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendRequest,SendResponse) ---_tiempo_--> (SendRequest)
		require((true || true) && (true || true));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((true || true) && (!(true || true))));  // Consulta 5
	}

	function consulta_6(string memory requestMessage) consulta public {
		// (SendRequest,SendResponse) ---SendRequest--> (SendResponse)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 6
	}

	function consulta_7(string memory responseMessage) consulta public {
		// (SendRequest,SendResponse) ---SendResponse--> (SendResponse)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (!(true || true))));  // Consulta 7
	}

	function consulta_8(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendRequest,SendResponse) ---_tiempo_--> (SendResponse)
		require((true || true) && (true || true));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((true || true) && (!(true || true))));  // Consulta 8
	}

	function consulta_9(string memory requestMessage) consulta public {
		// (SendRequest,SendResponse) ---SendRequest--> (SendRequest,SendResponse)
		require((true || true) && (true || true));
		SendRequest(requestMessage);
		assert(!((true || true) && (true || true)));  // Consulta 9
	}

	function consulta_10(string memory responseMessage) consulta public {
		// (SendRequest,SendResponse) ---SendResponse--> (SendRequest,SendResponse)
		require((true || true) && (true || true));
		SendResponse(responseMessage);
		assert(!((true || true) && (true || true)));  // Consulta 10
	}

	function consulta_11(uint avance_numero, uint avance_tiempo) consulta public {
		// (SendRequest,SendResponse) ---_tiempo_--> (SendRequest,SendResponse)
		require((true || true) && (true || true));
		_tiempo_(avance_numero, avance_tiempo);
		assert(!((true || true) && (true || true)));  // Consulta 11
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
