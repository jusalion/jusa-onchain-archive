// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

/// @title JusaStewardshipSplitter
/// @notice Immutable 90:10 creator-treasury and good-giving royalty splitter supporting both ETH and ERC-20 (e.g., WETH).
contract JusaStewardshipSplitter is Ownable2Step, ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant TREASURY_BPS = 9000;
    uint256 public constant GOOD_GIVING_BPS = 1000;
    uint256 public constant BPS_DENOMINATOR = 10000;

    address public treasuryRecipient;
    address public goodGivingRecipient;
    bool public recipientsLocked;

    error ZeroAddress();
    error DuplicateRecipients();
    error NothingToRelease();
    error EthTransferFailed();
    error RecipientsAreLocked();

    event EthReceived(address indexed sender, uint256 amount);
    event EthReleased(
        address indexed treasury,
        uint256 treasuryAmount,
        address indexed goodGiving,
        uint256 goodGivingAmount
    );
    event ERC20Released(
        address indexed token,
        address indexed treasury,
        uint256 treasuryAmount,
        address indexed goodGiving,
        uint256 goodGivingAmount
    );
    event RecipientsUpdated(address indexed newTreasury, address indexed newGoodGiving);
    event RecipientsLockedPermanent();

    constructor(
        address initialOwner,
        address treasury_,
        address goodGiving_
    ) Ownable(initialOwner) {
        if (treasury_ == address(0) || goodGiving_ == address(0)) revert ZeroAddress();
        if (treasury_ == goodGiving_) revert DuplicateRecipients();
        treasuryRecipient = treasury_;
        goodGivingRecipient = goodGiving_;
    }

    receive() external payable {
        emit EthReceived(msg.sender, msg.value);
    }

    /// @notice Splits 100% of contract ETH balance: 90% to treasuryRecipient, 10% to goodGivingRecipient.
    function release() external nonReentrant {
        uint256 balance = address(this).balance;
        if (balance == 0) revert NothingToRelease();

        uint256 goodGivingAmount = (balance * GOOD_GIVING_BPS) / BPS_DENOMINATOR;
        uint256 treasuryAmount = balance - goodGivingAmount;

        (bool okT, ) = treasuryRecipient.call{value: treasuryAmount}("");
        if (!okT) revert EthTransferFailed();

        (bool okG, ) = goodGivingRecipient.call{value: goodGivingAmount}("");
        if (!okG) revert EthTransferFailed();

        emit EthReleased(treasuryRecipient, treasuryAmount, goodGivingRecipient, goodGivingAmount);
    }

    /// @notice Splits 100% of contract ERC-20 balance (e.g., WETH from secondary offers): 90% treasury / 10% good-giving.
    function releaseERC20(address token) external nonReentrant {
        if (token == address(0)) revert ZeroAddress();
        IERC20 erc20 = IERC20(token);
        uint256 balance = erc20.balanceOf(address(this));
        if (balance == 0) revert NothingToRelease();

        uint256 goodGivingAmount = (balance * GOOD_GIVING_BPS) / BPS_DENOMINATOR;
        uint256 treasuryAmount = balance - goodGivingAmount;

        erc20.safeTransfer(treasuryRecipient, treasuryAmount);
        erc20.safeTransfer(goodGivingRecipient, goodGivingAmount);

        emit ERC20Released(token, treasuryRecipient, treasuryAmount, goodGivingRecipient, goodGivingAmount);
    }

    function updateRecipients(address newTreasury, address newGoodGiving) external onlyOwner {
        if (recipientsLocked) revert RecipientsAreLocked();
        if (newTreasury == address(0) || newGoodGiving == address(0)) revert ZeroAddress();
        if (newTreasury == newGoodGiving) revert DuplicateRecipients();
        treasuryRecipient = newTreasury;
        goodGivingRecipient = newGoodGiving;
        emit RecipientsUpdated(newTreasury, newGoodGiving);
    }

    /// @notice Irreversibly locks treasury and good-giving recipient addresses forever.
    function lockRecipients() external onlyOwner {
        recipientsLocked = true;
        emit RecipientsLockedPermanent();
    }
}
