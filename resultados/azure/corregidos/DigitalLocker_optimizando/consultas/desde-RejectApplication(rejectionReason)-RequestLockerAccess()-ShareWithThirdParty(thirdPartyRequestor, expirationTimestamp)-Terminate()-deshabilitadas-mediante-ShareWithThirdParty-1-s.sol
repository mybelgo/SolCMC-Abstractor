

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

	function consulta_0(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (BeginReviewProcess habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.Requested)));  // Consulta 0
	}

	function consulta_1(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (UploadDocuments habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.DocumentReview)));  // Consulta 1
	}

	function consulta_2(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (ShareWithThirdParty habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.AvailableToShare)));  // Consulta 2
	}

	function consulta_3(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (AcceptSharingRequest habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.SharingRequestPending)));  // Consulta 3
	}

	function consulta_4(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (RejectSharingRequest habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.SharingRequestPending)));  // Consulta 4
	}

	function consulta_5(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (RequestLockerAccess habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.AvailableToShare)));  // Consulta 5
	}

	function consulta_6(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (ReleaseLockerAccess habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.SharingWithThirdParty)));  // Consulta 6
	}

	function consulta_7(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (RevokeAccessFromThirdParty habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State == StateType.SharingWithThirdParty)));  // Consulta 7
	}

	function consulta_8(address thirdPartyRequestor, uint expirationTimestamp) consulta public {
		// (RejectApplication(rejectionReason)-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()) ---ShareWithThirdParty--> (Terminate habilitada)
		require((true || true) && ((State == StateType.AvailableToShare)) && ((State == StateType.AvailableToShare)) && ((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.Requested))) && (!((State == StateType.SharingRequestPending))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.SharingWithThirdParty))) && (!((State == StateType.DocumentReview))));
		ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp);
		assert(!((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)));  // Consulta 8
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
