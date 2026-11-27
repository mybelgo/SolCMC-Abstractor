pragma solidity 0.8.23;

contract HelloBlockchain
{
     //Set of States
    enum StateType { Request, Respond}

    //List of properties
    StateType public  State;
    address public  Requestor;
    address public  Responder;

    string public RequestMessage;
    string public ResponseMessage;

    // constructor function
    function _constructor_(string memory message) el_constructor public
    {
        Requestor = msg.sender;
        RequestMessage = message;
        State = StateType.Request;
    }

    // call this function to send a request
    function SendRequest(string memory requestMessage) fue_construido  public
    {
        if (Requestor != msg.sender)
        {
            revert();
        }

        RequestMessage = requestMessage;
        State = StateType.Request;
    }

    // call this function to send a response
    function SendResponse(string memory responseMessage) fue_construido  public
    {
        Responder = msg.sender;

        // call ContractUpdated() to record this action
        ResponseMessage = responseMessage;
        State = StateType.Respond;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete State; delete Requestor; delete Responder; delete RequestMessage; delete ResponseMessage; _; }

	function consulta_0(string memory responseMessage) consulta public {
		// (SendResponse(responseMessage)) ---SendResponse--> (SendRequest habilitada)
		require((((State == StateType.Request))) && (!(((State == StateType.Respond)))));
		SendResponse(responseMessage);
		assert(!(((State == StateType.Respond))));  // Consulta 0
	}

	function consulta_1(string memory responseMessage) consulta public {
		// (SendResponse(responseMessage)) ---SendResponse--> (SendResponse habilitada)
		require((((State == StateType.Request))) && (!(((State == StateType.Respond)))));
		SendResponse(responseMessage);
		assert(!(((State == StateType.Request))));  // Consulta 1
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
