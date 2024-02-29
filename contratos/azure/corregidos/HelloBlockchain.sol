contract HelloBlockchain {
	enum StateType {Request, Respond}
	
	StateType public State;
	address public Requestor;
	address public Responder;
	
	string public RequestMessage;
	string public ResponseMessage;
	
	
	constructor(string memory message) {
		Requestor = msg.sender;
		RequestMessage = message;
		State = StateType.Request;
	}
	
	
	function SendRequest(string memory requestMessage) public {
		require(State == StateType.Respond);
		
		if (Requestor != msg.sender) { revert(); }
		
		RequestMessage = requestMessage;
		State = StateType.Request;
	}
	
	
	function SendResponse(string memory responseMessage) public {
		require(State == StateType.Request);
		
		Responder = msg.sender;
		ResponseMessage = responseMessage;
		State = StateType.Respond;
	}
}

