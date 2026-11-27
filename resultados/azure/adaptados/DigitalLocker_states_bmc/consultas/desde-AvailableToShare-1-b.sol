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

	function consulta_0(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (Requested)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.Requested));  // Consulta 0
	}

	function consulta_1(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (DocumentReview)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.DocumentReview));  // Consulta 1
	}

	function consulta_2(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (AvailableToShare)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.AvailableToShare));  // Consulta 2
	}

	function consulta_3(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (SharingRequestPending)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 3
	}

	function consulta_4(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (SharingWithThirdParty)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 4
	}

	function consulta_5(string memory rejectionReason) consulta public {
		// (AvailableToShare) ---RejectApplication--> (Terminated)
		require(State == StateType.AvailableToShare);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.Terminated));  // Consulta 5
	}

	function consulta_6(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (Requested)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.Requested));  // Consulta 6
	}

	function consulta_7(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (DocumentReview)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.DocumentReview));  // Consulta 7
	}

	function consulta_8(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (AvailableToShare)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.AvailableToShare));  // Consulta 8
	}

	function consulta_9(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (SharingRequestPending)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 9
	}

	function consulta_10(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (SharingWithThirdParty)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 10
	}

	function consulta_11(address thirdPartyRequestor, string memory expirationDate, string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---ShareWithThirdParty--> (Terminated)
		require(State == StateType.AvailableToShare);
		ShareWithThirdParty(thirdPartyRequestor, expirationDate, intendedPurpose);
		assert(!(State == StateType.Terminated));  // Consulta 11
	}

	function consulta_12(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (Requested)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.Requested));  // Consulta 12
	}

	function consulta_13(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (DocumentReview)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.DocumentReview));  // Consulta 13
	}

	function consulta_14(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (AvailableToShare)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.AvailableToShare));  // Consulta 14
	}

	function consulta_15(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (SharingRequestPending)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 15
	}

	function consulta_16(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (SharingWithThirdParty)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 16
	}

	function consulta_17(string memory intendedPurpose) consulta public {
		// (AvailableToShare) ---RequestLockerAccess--> (Terminated)
		require(State == StateType.AvailableToShare);
		RequestLockerAccess(intendedPurpose);
		assert(!(State == StateType.Terminated));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (AvailableToShare) ---Terminate--> (Requested)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.Requested));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (AvailableToShare) ---Terminate--> (DocumentReview)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.DocumentReview));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (AvailableToShare) ---Terminate--> (AvailableToShare)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.AvailableToShare));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (AvailableToShare) ---Terminate--> (SharingRequestPending)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (AvailableToShare) ---Terminate--> (SharingWithThirdParty)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (AvailableToShare) ---Terminate--> (Terminated)
		require(State == StateType.AvailableToShare);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 23
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
