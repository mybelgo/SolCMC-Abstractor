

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

    function BeginReviewProcess() public
    {
        require(State == StateType.Requested);

        /* Need to update, likely with registry to confirm sender is agent
        Also need to add a function to re-assign the agent.
        */
        if (Owner == msg.sender)
        {
            revert();
        }

        BankAgent = msg.sender;

        LockerStatus = LockerStatusEnum.Pending;
        State = StateType.DocumentReview;
    }

    function RejectApplication(uint rejectionReason) internal
    {
        if (BankAgent != msg.sender)
        {
            revert();
        }

        RejectionReasonCode = rejectionReason;
        LockerStatus = LockerStatusEnum.Rejected;
        State = StateType.DocumentReview;
    }

    function UploadDocuments(uint lockerIdentifier, uint imageCode) public
    {
        require(State == StateType.DocumentReview);

        if (BankAgent != msg.sender)
        {
            revert();
        }

        LockerStatus = LockerStatusEnum.Approved;
        ImageCode = imageCode;
        LockerIdentifier = lockerIdentifier;
        State = StateType.AvailableToShare;
    }

    function ShareWithThirdParty(address thirdPartyRequestor, uint expirationTimestamp) public
    {
        require(State == StateType.AvailableToShare);

        if (Owner != msg.sender)
        {
            revert();
        }

        ThirdPartyRequestor = thirdPartyRequestor;
        CurrentAuthorizedUser = ThirdPartyRequestor;

        LockerStatus = LockerStatusEnum.Shared;
        HasIntendedPurpose = true;
        ExpirationTimestamp = expirationTimestamp;
        State = StateType.SharingWithThirdParty;
    }

    function AcceptSharingRequest() public
    {
        require(State == StateType.SharingRequestPending);

        if (Owner != msg.sender)
        {
            revert();
        }

        CurrentAuthorizedUser = ThirdPartyRequestor;
        State = StateType.SharingWithThirdParty;
    }

    function RejectSharingRequest() public
    {
        require(State == StateType.SharingRequestPending);

        if (Owner != msg.sender)
        {
            revert();
        }

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function RequestLockerAccess() public
    {
        require(State == StateType.AvailableToShare);

        if (Owner == msg.sender)
        {
            revert();
        }

        ThirdPartyRequestor = msg.sender;
        HasIntendedPurpose = true;
        State = StateType.SharingRequestPending;
    }

    function ReleaseLockerAccess() public
    {
        require(State == StateType.SharingWithThirdParty);

        if (CurrentAuthorizedUser != msg.sender)
        {
            revert();
        }

        LockerStatus = LockerStatusEnum.Available;
        ThirdPartyRequestor = address(0);
        CurrentAuthorizedUser = address(0);
        HasIntendedPurpose = false;
        State = StateType.AvailableToShare;
    }
    
    function RevokeAccessFromThirdParty() public
    {
        require(State == StateType.SharingWithThirdParty);

        if (Owner != msg.sender)
        {
            revert();
        }

        LockerStatus = LockerStatusEnum.Available;
        CurrentAuthorizedUser = address(0);
        State = StateType.AvailableToShare;
    }

    function Terminate() public
    {
        require(State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated);

        if (Owner != msg.sender)
        {
            revert();
        }

        CurrentAuthorizedUser = address(0);
        State = StateType.Terminated;
    }

	bool construido = false;
	modifier fue_construido { require(construido); _; }
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (Requested)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.Requested));  // Consulta 0
	}

	function consulta_1(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.DocumentReview));  // Consulta 1
	}

	function consulta_2(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.AvailableToShare));  // Consulta 2
	}

	function consulta_3(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.SharingRequestPending));  // Consulta 3
	}

	function consulta_4(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 4
	}

	function consulta_5(uint rejectionReason) consulta public {
		// (SharingRequestPending) ---RejectApplication--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RejectApplication(rejectionReason);
		assert(!(State == StateType.Terminated));  // Consulta 5
	}

	function consulta_6() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 6
	}

	function consulta_7() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 7
	}

	function consulta_8() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 8
	}

	function consulta_9() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 9
	}

	function consulta_10() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 10
	}

	function consulta_11() consulta public {
		// (SharingRequestPending) ---AcceptSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		AcceptSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 11
	}

	function consulta_12() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Requested)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Requested));  // Consulta 12
	}

	function consulta_13() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.DocumentReview));  // Consulta 13
	}

	function consulta_14() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.AvailableToShare));  // Consulta 14
	}

	function consulta_15() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 15
	}

	function consulta_16() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 16
	}

	function consulta_17() consulta public {
		// (SharingRequestPending) ---RejectSharingRequest--> (Terminated)
		require(State == StateType.SharingRequestPending);
		RejectSharingRequest();
		assert(!(State == StateType.Terminated));  // Consulta 17
	}

	function consulta_18() consulta public {
		// (SharingRequestPending) ---Terminate--> (Requested)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Requested));  // Consulta 18
	}

	function consulta_19() consulta public {
		// (SharingRequestPending) ---Terminate--> (DocumentReview)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.DocumentReview));  // Consulta 19
	}

	function consulta_20() consulta public {
		// (SharingRequestPending) ---Terminate--> (AvailableToShare)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.AvailableToShare));  // Consulta 20
	}

	function consulta_21() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingRequestPending)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingRequestPending));  // Consulta 21
	}

	function consulta_22() consulta public {
		// (SharingRequestPending) ---Terminate--> (SharingWithThirdParty)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.SharingWithThirdParty));  // Consulta 22
	}

	function consulta_23() consulta public {
		// (SharingRequestPending) ---Terminate--> (Terminated)
		require(State == StateType.SharingRequestPending);
		Terminate();
		assert(!(State == StateType.Terminated));  // Consulta 23
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
