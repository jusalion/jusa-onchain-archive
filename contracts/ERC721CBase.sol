// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

interface ICreatorToken {
    event TransferValidatorUpdated(address oldValidator, address newValidator);

    function getTransferValidator() external view returns (address validator);

    function getTransferValidationFunction() external view returns (bytes4 functionSignature, bool isViewFunction);

    function setTransferValidator(address validator) external;
}

interface ICreatorTokenTransferValidator {
    function validateTransfer(address caller, address from, address to, uint256 tokenId) external view;
}

/// @title ERC721CBase
/// @notice Minimal, gas-efficient ERC-721C creator-token standard implementation compatible with
///         OpenZeppelin v5 ERC721 and Limit Break's CreatorTokenTransferValidator v5 on Base.
/// @dev Default Limit Break V5 posture uses an Operator Whitelist (Seaport v1.6 hooks, legacy Payment
///      Processor V2 excluded) with EOA-only and Code-Length checks disabled so ERC-4337 smart wallets
///      and Safe multisigs remain compatible. Includes a 10-year permissionless sunset escape hatch.
abstract contract ERC721CBase is ERC721, ICreatorToken {
    /// @notice Limit Break CreatorTokenTransferValidator v5 deterministic EVM deployment (Base / Base Sepolia).
    address public constant DEFAULT_TRANSFER_VALIDATOR = 0x721C008fdff27BF06E7E123956E2Fe03B63342e3;
    uint256 public constant VALIDATOR_SUNSET_DURATION = 3650 days;

    uint256 public immutable VALIDATOR_SUNSET_TIMESTAMP;
    address private _transferValidator;
    bool public autoApproveTransfersFromValidator;
    bool public validatorPermanentlyRenounced;

    error InvalidTransferValidatorContract();
    error ValidatorPermanentlyRenounced();
    error SunsetNotReached();

    event AutomaticApprovalOfTransfersFromValidatorSet(bool autoApprove);
    event ValidatorPermanentlyRenouncedEarly(address indexed caller);
    event ValidatorPermanentlyRenouncedAfterSunset(address indexed caller);

    constructor() {
        VALIDATOR_SUNSET_TIMESTAMP = block.timestamp + VALIDATOR_SUNSET_DURATION;
    }

    function getTransferValidator() external view override returns (address validator) {
        return _transferValidator;
    }

    function getTransferValidationFunction()
        external
        pure
        override
        returns (bytes4 functionSignature, bool isViewFunction)
    {
        functionSignature = bytes4(keccak256("validateTransfer(address,address,address,uint256)"));
        isViewFunction = true;
    }

    function _setTransferValidator(address validator) internal {
        if (validatorPermanentlyRenounced) {
            revert ValidatorPermanentlyRenounced();
        }
        if (validator != address(0) && validator.code.length == 0) {
            revert InvalidTransferValidatorContract();
        }
        address oldValidator = _transferValidator;
        _transferValidator = validator;
        emit TransferValidatorUpdated(oldValidator, validator);
    }

    function _renounceValidatorEarly() internal {
        if (validatorPermanentlyRenounced) {
            revert ValidatorPermanentlyRenounced();
        }
        address oldValidator = _transferValidator;
        validatorPermanentlyRenounced = true;
        _transferValidator = address(0);
        autoApproveTransfersFromValidator = false;
        emit TransferValidatorUpdated(oldValidator, address(0));
        emit AutomaticApprovalOfTransfersFromValidatorSet(false);
        emit ValidatorPermanentlyRenouncedEarly(_msgSender());
    }

    /// @notice Permissionlessly disconnects the transfer validator forever once 10 years (3,650 days) have elapsed.
    function renounceValidatorAfterSunset() external {
        if (block.timestamp < VALIDATOR_SUNSET_TIMESTAMP) {
            revert SunsetNotReached();
        }
        if (validatorPermanentlyRenounced) {
            revert ValidatorPermanentlyRenounced();
        }
        address oldValidator = _transferValidator;
        validatorPermanentlyRenounced = true;
        _transferValidator = address(0);
        autoApproveTransfersFromValidator = false;
        emit TransferValidatorUpdated(oldValidator, address(0));
        emit AutomaticApprovalOfTransfersFromValidatorSet(false);
        emit ValidatorPermanentlyRenouncedAfterSunset(_msgSender());
    }

    function _setAutomaticApprovalOfTransfersFromValidator(bool autoApprove) internal {
        autoApproveTransfersFromValidator = autoApprove;
        emit AutomaticApprovalOfTransfersFromValidatorSet(autoApprove);
    }

    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        if (autoApproveTransfersFromValidator && operator == _transferValidator && operator != address(0)) {
            return true;
        }
        return super.isApprovedForAll(owner, operator);
    }

    function _update(address to, uint256 tokenId, address auth) internal virtual override returns (address) {
        address from = _ownerOf(tokenId);
        address validator = _transferValidator;
        if (from != address(0) && to != address(0) && validator != address(0)) {
            ICreatorTokenTransferValidator(validator).validateTransfer(_msgSender(), from, to, tokenId);
        }
        return super._update(to, tokenId, auth);
    }

    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return interfaceId == type(ICreatorToken).interfaceId || super.supportsInterface(interfaceId);
    }
}
