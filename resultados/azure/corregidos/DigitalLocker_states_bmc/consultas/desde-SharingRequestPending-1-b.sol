// https://github.com/j-godoy/PASCo/blob/main/Contracts/DigitalLocker_fixed.sol

contract DigitalLocker {
    enum StateType { Requested, DocumentReview, AvailableToShare, SharingRequestPending, SharingWithThirdParty, Terminated }
    address Owner;
    address BankAgent;
    uint LockerIdentifier;
    address CurrentAuthorizedUser;
    uint ExpirationTimestamp;
    uint ImageCode;
    address ThirdPartyRequestor;
    bool HasIntendedPurpose;
    enum LockerStatusEnum {Pending, Rejected, Approved, Shared, Available}
    LockerStatusEnum LockerStatus;
    uint RejectionReasonCode;
    StateType State;

    function _constructor_(address bankAgent) el_constructor public
    {
        Owner = msg.sender;

        State = StateType.Requested;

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

        //FIX: Add precondition
        require(State == StateType.Requested);

        BankAgent = msg.sender;

        LockerStatus = LockerStatusEnum.Pending;
        State = StateType.DocumentReview;
    }

    function RejectApplication(uint rejectionReason) fue_construido  internal
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        RejectionReasonCode = rejectionReason;
        LockerStatus = LockerStatusEnum.Rejected;
        State = StateType.DocumentReview;
    }

    function UploadDocuments(uint lockerIdentifier, uint imageCode) fue_construido  public
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.DocumentReview);


        LockerStatus = LockerStatusEnum.Approved;
        ImageCode = imageCode;
        LockerIdentifier = lockerIdentifier;
        State = StateType.AvailableToShare;
    }

    function ShareWithThirdParty(address thirdPartyRequestor, uint expirationTimestamp) fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.AvailableToShare);

        ThirdPartyRequestor = thirdPartyRequestor;
        CurrentAuthorizedUser = ThirdPartyRequestor;

        LockerStatus = LockerStatusEnum.Shared;
        HasIntendedPurpose = true;
        ExpirationTimestamp = expirationTimestamp;
        State = StateType.SharingWithThirdParty;
    }

    function AcceptSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingRequestPending);

        CurrentAuthorizedUser = ThirdPartyRequestor;
        State = StateType.SharingWithThirdParty;
    }

    function RejectSharingRequest() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingRequestPending);

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function RequestLockerAccess() fue_construido  public
    {
        if (Owner == msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.AvailableToShare);

        ThirdPartyRequestor = msg.sender;
        HasIntendedPurpose = true;
        State = StateType.SharingRequestPending;
    }

    function ReleaseLockerAccess() fue_construido  public
    {

        if (CurrentAuthorizedUser != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingWithThirdParty);

        LockerStatus = LockerStatusEnum.Available;
        ThirdPartyRequestor = address(0);
        CurrentAuthorizedUser = address(0);
        HasIntendedPurpose = false;
        State = StateType.AvailableToShare;
    }
    
    function RevokeAccessFromThirdParty() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State == StateType.SharingWithThirdParty);

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function Terminate() fue_construido  public
    {
        if (Owner != msg.sender)
        {
            revert();
        }

        //FIX: Add precondition
        require(State != StateType.Requested &&
                State != StateType.DocumentReview &&
                State != StateType.Terminated);

        CurrentAuthorizedUser = address(0);
        State = StateType.Terminated;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; delete Owner; delete BankAgent; delete LockerIdentifier; delete CurrentAuthorizedUser; delete ExpirationTimestamp; delete ImageCode; delete ThirdPartyRequestor; delete HasIntendedPurpose; delete LockerStatus; delete RejectionReasonCode; delete State; _; }

	function consulta_0() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 0
	}

	function consulta_1() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 1
	}

	function consulta_2() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 2
	}

	function consulta_3() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 3
	}

	function consulta_4() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 4
	}

	function consulta_5() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (SharingRequestPending) ---Terminate--> (Requested)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Requested));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (SharingRequestPending) ---Terminate--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.DocumentReview));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (SharingRequestPending) ---Terminate--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.AvailableToShare));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (SharingRequestPending) ---Terminate--> (Terminated)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 17
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
