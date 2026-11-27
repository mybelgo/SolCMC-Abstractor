pragma solidity 0.8.23;

contract DigitalLocker
{
    enum StateType { Requested, DocumentReview, AvailableToShare, SharingRequestPending, SharingWithThirdParty, Terminated }
    address public Owner;
    address public BankAgent;
    string public LockerFriendlyName;
    string public LockerIdentifier;
    address public CurrentAuthorizedUser;
    string public ExpirationDate;
    string public Image;
    address public ThirdPartyRequestor;
    string public IntendedPurpose;
    string public LockerStatus;
    string public RejectionReason;
    StateType public State;

    function _constructor_(string memory lockerFriendlyName, address bankAgent) el_constructor public
    {
        Owner = msg.sender;
        LockerFriendlyName = lockerFriendlyName;

        State = StateType.DocumentReview; //////////////// should be StateType.Requested?

        BankAgent = bankAgent;
    }

    function BeginReviewProcess() fue_construido  public
    {
        /* Need to update, likely with registry to confirm sender is agent
        Also need to add a function to re-assign the agent.
        */
        if (Owner == msg.sender)
        {
            revert();
        }
        BankAgent = msg.sender;

        LockerStatus = "Pending";
        State = StateType.DocumentReview;
    }

    function RejectApplication(string memory rejectionReason) fue_construido  public
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        RejectionReason = rejectionReason;
        LockerStatus = "Rejected";
        State = StateType.DocumentReview;
    }

    function UploadDocuments(string memory lockerIdentifier, string memory image) fue_construido  public
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }
        LockerStatus = "Approved";
        Image = image;
        LockerIdentifier = lockerIdentifier;
        State = StateType.AvailableToShare;
    }

    function ShareWithThirdParty(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        ThirdPartyRequestor = thirdPartyRequestor;
        CurrentAuthorizedUser = ThirdPartyRequestor;

        LockerStatus = "Shared";
        IntendedPurpose = intendedPurpose;
        ExpirationDate = expirationDate;
        State = StateType.SharingWithThirdParty;
    }

    function AcceptSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        CurrentAuthorizedUser = ThirdPartyRequestor;
        State = StateType.SharingWithThirdParty;
    }

    function RejectSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }
        LockerStatus = "Available";
        CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
        State = StateType.AvailableToShare;
    }

    function RequestLockerAccess(string memory intendedPurpose) fue_construido  public
    {
        if (Owner == msg.sender)
        {
            revert();
        }

        ThirdPartyRequestor = msg.sender;
        IntendedPurpose = intendedPurpose;
        State = StateType.SharingRequestPending;
    }

    function ReleaseLockerAccess() fue_construido  public
    {

        if (CurrentAuthorizedUser != msg.sender)
        {
            revert();
        }
        LockerStatus = "Available";
        ThirdPartyRequestor = 0x0000000000000000000000000000000000000000;
        CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
        IntendedPurpose = "";
        State = StateType.AvailableToShare;
    }
    
    function RevokeAccessFromThirdParty() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }
        LockerStatus = "Available";
        CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
        State = StateType.AvailableToShare;
    }

    function Terminate() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }
        CurrentAuthorizedUser = 0x0000000000000000000000000000000000000000;
        State = StateType.Terminated;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete Owner; delete BankAgent; delete LockerFriendlyName; delete LockerIdentifier; delete CurrentAuthorizedUser; delete ExpirationDate; delete Image; delete ThirdPartyRequestor; delete IntendedPurpose; delete LockerStatus; delete RejectionReason; delete State; _; }

	function consulta_0(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (BeginReviewProcess habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.Requested))));  // Consulta 0
	}

	function consulta_1(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (RejectApplication habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(true));  // Consulta 1
	}

	function consulta_2(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (UploadDocuments habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.DocumentReview))));  // Consulta 2
	}

	function consulta_3(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (ShareWithThirdParty habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.AvailableToShare))));  // Consulta 3
	}

	function consulta_4(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (AcceptSharingRequest habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.SharingRequestPending))));  // Consulta 4
	}

	function consulta_5(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (RejectSharingRequest habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.SharingRequestPending))));  // Consulta 5
	}

	function consulta_6(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (RequestLockerAccess habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.AvailableToShare))));  // Consulta 6
	}

	function consulta_7(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (ReleaseLockerAccess habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.SharingWithThirdParty))));  // Consulta 7
	}

	function consulta_8(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (RevokeAccessFromThirdParty habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State == StateType.SharingWithThirdParty))));  // Consulta 8
	}

	function consulta_9(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess(intendedPurpose)-ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose)-Terminate()) ---ShareWithThirdParty--> (Terminate habilitada)
		require(true && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview)))));
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))));  // Consulta 9
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
