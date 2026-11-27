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

	function consulta_0(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication(rejectionReason)-UploadDocuments(lockerIdentifier, image)) ---UploadDocuments--> (RejectApplication deshabilitada)
		require(true && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, image);
		assert(!(!true));  // Consulta 0
	}

	function consulta_1(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication(rejectionReason)-UploadDocuments(lockerIdentifier, image)) ---UploadDocuments--> (ShareWithThirdParty deshabilitada)
		require(true && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, image);
		assert(!(!(((State == StateType.AvailableToShare)))));  // Consulta 1
	}

	function consulta_2(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication(rejectionReason)-UploadDocuments(lockerIdentifier, image)) ---UploadDocuments--> (RequestLockerAccess deshabilitada)
		require(true && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, image);
		assert(!(!(((State == StateType.AvailableToShare)))));  // Consulta 2
	}

	function consulta_3(string memory lockerIdentifier, string memory image) consulta public {
		// (RejectApplication(rejectionReason)-UploadDocuments(lockerIdentifier, image)) ---UploadDocuments--> (Terminate deshabilitada)
		require(true && (((State == StateType.DocumentReview))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.Requested)))) && (!(((State == StateType.SharingRequestPending)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State == StateType.SharingWithThirdParty)))) && (!(((State == StateType.AvailableToShare)))) && (!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));
		UploadDocuments(lockerIdentifier, image);
		assert(!(!(((State != StateType.Requested && State != StateType.DocumentReview && State != StateType.Terminated)))));  // Consulta 3
	}

	bool consultado = false;
	modifier consulta { require(!consultado); consultado = true; _; }}
