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
	modifier el_constructor { require(!construido); construido = true; _; }

	function consulta_0(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview)))));  // Consulta 0
	}

	function consulta_1(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested))))));  // Consulta 1
	}

	function consulta_2(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.DocumentReview))))));  // Consulta 2
	}

	function consulta_3(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 3
	}

	function consulta_4(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 4
	}

	function consulta_5(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 5
	}

	function consulta_6(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 6
	}

	function consulta_7(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 7
	}

	function consulta_8(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 8
	}

	function consulta_9(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 9
	}

	function consulta_10(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 10
	}

	function consulta_11(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 11
	}

	function consulta_12(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested))))));  // Consulta 12
	}

	function consulta_13(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 13
	}

	function consulta_14(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 14
	}

	function consulta_15(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 15
	}

	function consulta_16(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 16
	}

	function consulta_17(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 17
	}

	function consulta_18(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 18
	}

	function consulta_19(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 19
	}

	function consulta_20(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 20
	}

	function consulta_21(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 21
	}

	function consulta_22(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 22
	}

	function consulta_23(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 23
	}

	function consulta_24(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 24
	}

	function consulta_25(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 25
	}

	function consulta_26(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 26
	}

	function consulta_27(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 27
	}

	function consulta_28(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 28
	}

	function consulta_29(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 29
	}

	function consulta_30(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 30
	}

	function consulta_31(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 31
	}

	function consulta_32(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 32
	}

	function consulta_33(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 33
	}

	function consulta_34(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 34
	}

	function consulta_35(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 35
	}

	function consulta_36(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 36
	}

	function consulta_37(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 37
	}

	function consulta_38(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 38
	}

	function consulta_39(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 39
	}

	function consulta_40(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 40
	}

	function consulta_41(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 41
	}

	function consulta_42(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 42
	}

	function consulta_43(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 43
	}

	function consulta_44(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 44
	}

	function consulta_45(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 45
	}

	function consulta_46(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 46
	}

	function consulta_47(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 47
	}

	function consulta_48(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 48
	}

	function consulta_49(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 49
	}

	function consulta_50(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 50
	}

	function consulta_51(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 51
	}

	function consulta_52(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 52
	}

	function consulta_53(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 53
	}

	function consulta_54(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 54
	}

	function consulta_55(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 55
	}

	function consulta_56(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 56
	}

	function consulta_57(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 57
	}

	function consulta_58(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 58
	}

	function consulta_59(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending))))));  // Consulta 59
	}

	function consulta_60(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 60
	}

	function consulta_61(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 61
	}

	function consulta_62(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 62
	}

	function consulta_63(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 63
	}

	function consulta_64(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 64
	}

	function consulta_65(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 65
	}

	function consulta_66(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 66
	}

	function consulta_67(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 67
	}

	function consulta_68(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 68
	}

	function consulta_69(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 69
	}

	function consulta_70(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 70
	}

	function consulta_71(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 71
	}

	function consulta_72(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 72
	}

	function consulta_73(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 73
	}

	function consulta_74(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 74
	}

	function consulta_75(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 75
	}

	function consulta_76(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 76
	}

	function consulta_77(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 77
	}

	function consulta_78(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 78
	}

	function consulta_79(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 79
	}

	function consulta_80(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 80
	}

	function consulta_81(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 81
	}

	function consulta_82(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 82
	}

	function consulta_83(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 83
	}

	function consulta_84(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 84
	}

	function consulta_85(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 85
	}

	function consulta_86(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 86
	}

	function consulta_87(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 87
	}

	function consulta_88(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 88
	}

	function consulta_89(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 89
	}

	function consulta_90(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 90
	}

	function consulta_91(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 91
	}

	function consulta_92(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 92
	}

	function consulta_93(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 93
	}

	function consulta_94(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 94
	}

	function consulta_95(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 95
	}

	function consulta_96(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 96
	}

	function consulta_97(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 97
	}

	function consulta_98(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 98
	}

	function consulta_99(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 99
	}

	function consulta_100(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 100
	}

	function consulta_101(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 101
	}

	function consulta_102(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 102
	}

	function consulta_103(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 103
	}

	function consulta_104(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 104
	}

	function consulta_105(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 105
	}

	function consulta_106(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 106
	}

	function consulta_107(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 107
	}

	function consulta_108(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 108
	}

	function consulta_109(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 109
	}

	function consulta_110(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 110
	}

	function consulta_111(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 111
	}

	function consulta_112(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 112
	}

	function consulta_113(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 113
	}

	function consulta_114(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 114
	}

	function consulta_115(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 115
	}

	function consulta_116(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 116
	}

	function consulta_117(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 117
	}

	function consulta_118(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 118
	}

	function consulta_119(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 119
	}

	function consulta_120(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 120
	}

	function consulta_121(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 121
	}

	function consulta_122(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 122
	}

	function consulta_123(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 123
	}

	function consulta_124(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 124
	}

	function consulta_125(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 125
	}

	function consulta_126(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 126
	}

	function consulta_127(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 127
	}

	function consulta_128(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 128
	}

	function consulta_129(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 129
	}

	function consulta_130(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 130
	}

	function consulta_131(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 131
	}

	function consulta_132(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 132
	}

	function consulta_133(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 133
	}

	function consulta_134(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 134
	}

	function consulta_135(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 135
	}

	function consulta_136(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 136
	}

	function consulta_137(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 137
	}

	function consulta_138(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 138
	}

	function consulta_139(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 139
	}

	function consulta_140(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 140
	}

	function consulta_141(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 141
	}

	function consulta_142(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 142
	}

	function consulta_143(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 143
	}

	function consulta_144(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 144
	}

	function consulta_145(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 145
	}

	function consulta_146(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 146
	}

	function consulta_147(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 147
	}

	function consulta_148(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 148
	}

	function consulta_149(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 149
	}

	function consulta_150(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 150
	}

	function consulta_151(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 151
	}

	function consulta_152(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 152
	}

	function consulta_153(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 153
	}

	function consulta_154(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 154
	}

	function consulta_155(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 155
	}

	function consulta_156(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 156
	}

	function consulta_157(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 157
	}

	function consulta_158(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 158
	}

	function consulta_159(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 159
	}

	function consulta_160(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 160
	}

	function consulta_161(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 161
	}

	function consulta_162(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 162
	}

	function consulta_163(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 163
	}

	function consulta_164(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 164
	}

	function consulta_165(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 165
	}

	function consulta_166(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 166
	}

	function consulta_167(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 167
	}

	function consulta_168(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 168
	}

	function consulta_169(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 169
	}

	function consulta_170(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 170
	}

	function consulta_171(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 171
	}

	function consulta_172(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 172
	}

	function consulta_173(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 173
	}

	function consulta_174(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 174
	}

	function consulta_175(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 175
	}

	function consulta_176(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 176
	}

	function consulta_177(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 177
	}

	function consulta_178(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 178
	}

	function consulta_179(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 179
	}

	function consulta_180(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 180
	}

	function consulta_181(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 181
	}

	function consulta_182(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 182
	}

	function consulta_183(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 183
	}

	function consulta_184(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 184
	}

	function consulta_185(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 185
	}

	function consulta_186(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 186
	}

	function consulta_187(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 187
	}

	function consulta_188(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 188
	}

	function consulta_189(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 189
	}

	function consulta_190(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 190
	}

	function consulta_191(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 191
	}

	function consulta_192(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 192
	}

	function consulta_193(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 193
	}

	function consulta_194(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 194
	}

	function consulta_195(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 195
	}

	function consulta_196(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 196
	}

	function consulta_197(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 197
	}

	function consulta_198(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 198
	}

	function consulta_199(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 199
	}

	function consulta_200(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 200
	}

	function consulta_201(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 201
	}

	function consulta_202(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 202
	}

	function consulta_203(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 203
	}

	function consulta_204(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 204
	}

	function consulta_205(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 205
	}

	function consulta_206(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 206
	}

	function consulta_207(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 207
	}

	function consulta_208(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 208
	}

	function consulta_209(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 209
	}

	function consulta_210(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 210
	}

	function consulta_211(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 211
	}

	function consulta_212(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 212
	}

	function consulta_213(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 213
	}

	function consulta_214(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 214
	}

	function consulta_215(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 215
	}

	function consulta_216(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 216
	}

	function consulta_217(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 217
	}

	function consulta_218(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 218
	}

	function consulta_219(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 219
	}

	function consulta_220(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 220
	}

	function consulta_221(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 221
	}

	function consulta_222(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 222
	}

	function consulta_223(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 223
	}

	function consulta_224(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 224
	}

	function consulta_225(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 225
	}

	function consulta_226(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 226
	}

	function consulta_227(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 227
	}

	function consulta_228(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 228
	}

	function consulta_229(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 229
	}

	function consulta_230(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 230
	}

	function consulta_231(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 231
	}

	function consulta_232(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 232
	}

	function consulta_233(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 233
	}

	function consulta_234(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 234
	}

	function consulta_235(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 235
	}

	function consulta_236(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 236
	}

	function consulta_237(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 237
	}

	function consulta_238(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 238
	}

	function consulta_239(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 239
	}

	function consulta_240(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 240
	}

	function consulta_241(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 241
	}

	function consulta_242(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 242
	}

	function consulta_243(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 243
	}

	function consulta_244(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 244
	}

	function consulta_245(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 245
	}

	function consulta_246(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 246
	}

	function consulta_247(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 247
	}

	function consulta_248(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 248
	}

	function consulta_249(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 249
	}

	function consulta_250(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 250
	}

	function consulta_251(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 251
	}

	function consulta_252(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 252
	}

	function consulta_253(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 253
	}

	function consulta_254(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 254
	}

	function consulta_255(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 255
	}

	function consulta_256(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 256
	}

	function consulta_257(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 257
	}

	function consulta_258(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 258
	}

	function consulta_259(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 259
	}

	function consulta_260(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 260
	}

	function consulta_261(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 261
	}

	function consulta_262(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 262
	}

	function consulta_263(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 263
	}

	function consulta_264(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 264
	}

	function consulta_265(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 265
	}

	function consulta_266(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 266
	}

	function consulta_267(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 267
	}

	function consulta_268(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 268
	}

	function consulta_269(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 269
	}

	function consulta_270(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 270
	}

	function consulta_271(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 271
	}

	function consulta_272(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 272
	}

	function consulta_273(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 273
	}

	function consulta_274(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 274
	}

	function consulta_275(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 275
	}

	function consulta_276(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 276
	}

	function consulta_277(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 277
	}

	function consulta_278(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 278
	}

	function consulta_279(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 279
	}

	function consulta_280(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 280
	}

	function consulta_281(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 281
	}

	function consulta_282(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 282
	}

	function consulta_283(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 283
	}

	function consulta_284(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 284
	}

	function consulta_285(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 285
	}

	function consulta_286(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 286
	}

	function consulta_287(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 287
	}

	function consulta_288(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 288
	}

	function consulta_289(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 289
	}

	function consulta_290(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 290
	}

	function consulta_291(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 291
	}

	function consulta_292(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 292
	}

	function consulta_293(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 293
	}

	function consulta_294(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 294
	}

	function consulta_295(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 295
	}

	function consulta_296(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 296
	}

	function consulta_297(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 297
	}

	function consulta_298(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 298
	}

	function consulta_299(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 299
	}

	function consulta_300(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 300
	}

	function consulta_301(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 301
	}

	function consulta_302(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 302
	}

	function consulta_303(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 303
	}

	function consulta_304(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 304
	}

	function consulta_305(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 305
	}

	function consulta_306(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 306
	}

	function consulta_307(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 307
	}

	function consulta_308(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 308
	}

	function consulta_309(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 309
	}

	function consulta_310(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 310
	}

	function consulta_311(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 311
	}

	function consulta_312(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 312
	}

	function consulta_313(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 313
	}

	function consulta_314(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 314
	}

	function consulta_315(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 315
	}

	function consulta_316(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 316
	}

	function consulta_317(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 317
	}

	function consulta_318(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 318
	}

	function consulta_319(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 319
	}

	function consulta_320(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 320
	}

	function consulta_321(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 321
	}

	function consulta_322(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 322
	}

	function consulta_323(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 323
	}

	function consulta_324(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 324
	}

	function consulta_325(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 325
	}

	function consulta_326(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 326
	}

	function consulta_327(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 327
	}

	function consulta_328(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 328
	}

	function consulta_329(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 329
	}

	function consulta_330(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 330
	}

	function consulta_331(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 331
	}

	function consulta_332(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 332
	}

	function consulta_333(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 333
	}

	function consulta_334(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 334
	}

	function consulta_335(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 335
	}

	function consulta_336(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 336
	}

	function consulta_337(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 337
	}

	function consulta_338(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 338
	}

	function consulta_339(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 339
	}

	function consulta_340(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 340
	}

	function consulta_341(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 341
	}

	function consulta_342(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 342
	}

	function consulta_343(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 343
	}

	function consulta_344(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 344
	}

	function consulta_345(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 345
	}

	function consulta_346(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 346
	}

	function consulta_347(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 347
	}

	function consulta_348(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 348
	}

	function consulta_349(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 349
	}

	function consulta_350(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 350
	}

	function consulta_351(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 351
	}

	function consulta_352(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 352
	}

	function consulta_353(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 353
	}

	function consulta_354(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 354
	}

	function consulta_355(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 355
	}

	function consulta_356(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 356
	}

	function consulta_357(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 357
	}

	function consulta_358(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 358
	}

	function consulta_359(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 359
	}

	function consulta_360(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 360
	}

	function consulta_361(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 361
	}

	function consulta_362(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 362
	}

	function consulta_363(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 363
	}

	function consulta_364(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 364
	}

	function consulta_365(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 365
	}

	function consulta_366(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 366
	}

	function consulta_367(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 367
	}

	function consulta_368(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 368
	}

	function consulta_369(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 369
	}

	function consulta_370(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 370
	}

	function consulta_371(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 371
	}

	function consulta_372(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 372
	}

	function consulta_373(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 373
	}

	function consulta_374(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 374
	}

	function consulta_375(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 375
	}

	function consulta_376(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 376
	}

	function consulta_377(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 377
	}

	function consulta_378(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 378
	}

	function consulta_379(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 379
	}

	function consulta_380(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 380
	}

	function consulta_381(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 381
	}

	function consulta_382(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 382
	}

	function consulta_383(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 383
	}

	function consulta_384(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 384
	}

	function consulta_385(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 385
	}

	function consulta_386(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 386
	}

	function consulta_387(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 387
	}

	function consulta_388(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 388
	}

	function consulta_389(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 389
	}

	function consulta_390(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 390
	}

	function consulta_391(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 391
	}

	function consulta_392(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 392
	}

	function consulta_393(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 393
	}

	function consulta_394(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 394
	}

	function consulta_395(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 395
	}

	function consulta_396(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 396
	}

	function consulta_397(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 397
	}

	function consulta_398(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 398
	}

	function consulta_399(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 399
	}

	function consulta_400(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 400
	}

	function consulta_401(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 401
	}

	function consulta_402(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 402
	}

	function consulta_403(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 403
	}

	function consulta_404(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 404
	}

	function consulta_405(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 405
	}

	function consulta_406(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 406
	}

	function consulta_407(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 407
	}

	function consulta_408(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 408
	}

	function consulta_409(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 409
	}

	function consulta_410(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 410
	}

	function consulta_411(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 411
	}

	function consulta_412(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 412
	}

	function consulta_413(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 413
	}

	function consulta_414(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 414
	}

	function consulta_415(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 415
	}

	function consulta_416(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 416
	}

	function consulta_417(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 417
	}

	function consulta_418(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 418
	}

	function consulta_419(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 419
	}

	function consulta_420(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 420
	}

	function consulta_421(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 421
	}

	function consulta_422(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 422
	}

	function consulta_423(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 423
	}

	function consulta_424(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 424
	}

	function consulta_425(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 425
	}

	function consulta_426(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 426
	}

	function consulta_427(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 427
	}

	function consulta_428(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 428
	}

	function consulta_429(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 429
	}

	function consulta_430(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 430
	}

	function consulta_431(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 431
	}

	function consulta_432(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty))))));  // Consulta 432
	}

	function consulta_433(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 433
	}

	function consulta_434(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 434
	}

	function consulta_435(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 435
	}

	function consulta_436(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 436
	}

	function consulta_437(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 437
	}

	function consulta_438(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 438
	}

	function consulta_439(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 439
	}

	function consulta_440(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 440
	}

	function consulta_441(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 441
	}

	function consulta_442(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 442
	}

	function consulta_443(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 443
	}

	function consulta_444(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 444
	}

	function consulta_445(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 445
	}

	function consulta_446(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 446
	}

	function consulta_447(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 447
	}

	function consulta_448(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 448
	}

	function consulta_449(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 449
	}

	function consulta_450(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 450
	}

	function consulta_451(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 451
	}

	function consulta_452(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 452
	}

	function consulta_453(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 453
	}

	function consulta_454(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 454
	}

	function consulta_455(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 455
	}

	function consulta_456(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 456
	}

	function consulta_457(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 457
	}

	function consulta_458(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 458
	}

	function consulta_459(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 459
	}

	function consulta_460(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 460
	}

	function consulta_461(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 461
	}

	function consulta_462(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 462
	}

	function consulta_463(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 463
	}

	function consulta_464(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 464
	}

	function consulta_465(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 465
	}

	function consulta_466(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 466
	}

	function consulta_467(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 467
	}

	function consulta_468(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 468
	}

	function consulta_469(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 469
	}

	function consulta_470(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 470
	}

	function consulta_471(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 471
	}

	function consulta_472(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 472
	}

	function consulta_473(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 473
	}

	function consulta_474(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 474
	}

	function consulta_475(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 475
	}

	function consulta_476(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 476
	}

	function consulta_477(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 477
	}

	function consulta_478(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 478
	}

	function consulta_479(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 479
	}

	function consulta_480(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-RejectSharingRequest())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 480
	}

	function consulta_481(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 481
	}

	function consulta_482(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 482
	}

	function consulta_483(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 483
	}

	function consulta_484(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 484
	}

	function consulta_485(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 485
	}

	function consulta_486(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 486
	}

	function consulta_487(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (Terminate()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare))))));  // Consulta 487
	}

	function consulta_488(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 488
	}

	function consulta_489(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 489
	}

	function consulta_490(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 490
	}

	function consulta_491(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 491
	}

	function consulta_492(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 492
	}

	function consulta_493(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp)-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 493
	}

	function consulta_494(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 494
	}

	function consulta_495(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 495
	}

	function consulta_496(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 496
	}

	function consulta_497(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 497
	}

	function consulta_498(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-RejectSharingRequest())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 498
	}

	function consulta_499(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest()-BeginReviewProcess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 499
	}

	function consulta_500(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 500
	}

	function consulta_501(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess()-UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 501
	}

	function consulta_502(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (Terminate())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 502
	}

	function consulta_503(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RevokeAccessFromThirdParty())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 503
	}

	function consulta_504(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ReleaseLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingWithThirdParty))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 504
	}

	function consulta_505(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RequestLockerAccess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 505
	}

	function consulta_506(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (RejectSharingRequest())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 506
	}

	function consulta_507(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (AcceptSharingRequest())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.SharingRequestPending))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 507
	}

	function consulta_508(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (ShareWithThirdParty(thirdPartyRequestor, expirationTimestamp))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.AvailableToShare))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 508
	}

	function consulta_509(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (UploadDocuments(lockerIdentifier, imageCode))
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated))))));  // Consulta 509
	}

	function consulta_510(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> (BeginReviewProcess())
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((((State == StateType.Requested))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 510
	}

	function consulta_511(uint lockerIdentifier, uint imageCode) consulta public {
		// (UploadDocuments(lockerIdentifier, imageCode)) ---UploadDocuments--> ()
		require((((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, imageCode);
		assert(!((!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))) && (!(((State == StateType.DocumentReview))))));  // Consulta 511
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
