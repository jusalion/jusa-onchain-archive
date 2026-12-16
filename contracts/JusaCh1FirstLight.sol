// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {ERC2981} from "@openzeppelin/contracts/token/common/ERC2981.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {ERC721CBase} from "./ERC721CBase.sol";
import {JusaCh1Renderer} from "./JusaCh1Renderer.sol";

/// @title JusaCh1FirstLight
/// @notice JUSA Chapter 1: Origin: First Light (77 Edition + Token #0 Origin Anchor) on Base.
/// @dev ERC-721C enforced 5% royalties routed to JusaStewardshipSplitter (90:10),
///      100% pure on-chain SVG via SSTORE2 JusaCh1Renderer, and Commit-Execute anti-snipe free mint.
contract JusaCh1FirstLight is ERC721CBase, ERC2981, Ownable2Step, ReentrancyGuard {
    /// @notice Immutable SHA-256 Binary Merkle Root of Ch.1 v2C provenance assets (Token #0 + #001..#077)
    bytes32 public constant PROVENANCE_MERKLE_ROOT =
        0x8fba7c6f4706f817e65fac64a5208a8e489533faa9f5b20dc0c6ff25937dc7b9;
    /// @notice Immutable SHA-256 digest of JUSA_ARCHIVAL_CHARTER_v1_0.md (Collector Ownership vs Creator Copyright)
    bytes32 public constant ARCHIVAL_CHARTER_SHA256 =
        0x86efcdaf6033751285a947b195741a9774dfaec2f3b7a6d4b1ee2254e77d09fe;

    uint256 public constant COMMUNITY_SUPPLY = 70;
    uint256 public constant VAULT_SUPPLY = 7;
    uint96 public constant ROYALTY_FEE_BPS = 500; // 5.00%

    JusaCh1Renderer public renderer;
    bytes32 public allowlistMerkleRoot;
    bool public allowlistActive;
    bool public vaultMinted;
    bool public metadataFrozen;

    uint256 public communityMinted;
    mapping(address => bool) public hasClaimed;
    mapping(address => uint256) public pendingCommitBlock;
    mapping(uint256 => uint8) public tokenToCatalogId;

    // 70 remaining Community/VIP slots (excluding Anchor #0 and Vault {1,11,25,35,43,58,74})
    uint8[70] private _remainingPool = [
        2, 3, 4, 5, 6, 7, 8, 9, 10,
        12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24,
        26, 27, 28, 29, 30, 31, 32, 33, 34,
        36, 37, 38, 39, 40, 41, 42,
        44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57,
        59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73,
        75, 76, 77
    ];

    error MetadataLocked();
    error AlreadyMintedVault();
    error MintNotActive();
    error InvalidProof();
    error AlreadyClaimed();
    error SoldOut();
    error NoCommitFound();
    error CommitTooRecent();
    error CommitExpired();
    error NonExistentToken();
    error ZeroAddress();
    error InvalidMuseumReserveConfig();

    event VaultAndAnchorMinted(address indexed vaultRecipient);
    event MuseumReserveAllocated(address indexed museumReserveRecipient, uint8 museumReserveCount);
    event ClaimCommitted(address indexed account, uint256 targetBlock);
    event CommunityMinted(address indexed minter, uint256 indexed tokenId, uint8 catalogId);
    event AllowlistRootUpdated(bytes32 indexed newRoot);
    event MetadataFrozenPermanent();

    constructor(
        address initialOwner,
        address stewardshipSplitter,
        address rendererAddr,
        bytes32 initialAllowlistRoot,
        address transferValidator
    ) ERC721("JUSA Ch.1: Origin First Light", "JUSACH1") Ownable(initialOwner) {
        if (stewardshipSplitter == address(0) || rendererAddr == address(0)) revert ZeroAddress();
        renderer = JusaCh1Renderer(rendererAddr);
        allowlistMerkleRoot = initialAllowlistRoot;
        _setDefaultRoyalty(stewardshipSplitter, ROYALTY_FEE_BPS);
        _setTransferValidator(transferValidator);
    }

    /// @notice Mints Token #0 Anchor + 7 curated Vault editions (#001,#011,#025,#035,#043,#058,#074) once.
    function mintVaultAndAnchor(address vaultRecipient) external nonReentrant onlyOwner {
        _mintVaultAndAnchor(vaultRecipient, vaultRecipient, 0);
    }

    /// @notice Mints Token #0 Anchor + 7 Vault editions with optional split routing of 1..4 Vault slots to a dedicated Museum Reserve.
    function mintVaultAndAnchor(
        address vaultRecipient,
        address museumReserveRecipient,
        uint8 museumReserveCount
    ) external nonReentrant onlyOwner {
        _mintVaultAndAnchor(vaultRecipient, museumReserveRecipient, museumReserveCount);
    }

    function _mintVaultAndAnchor(
        address vaultRecipient,
        address museumReserveRecipient,
        uint8 museumReserveCount
    ) internal {
        if (vaultMinted) revert AlreadyMintedVault();
        if (vaultRecipient == address(0)) revert ZeroAddress();
        if (museumReserveCount > 4) revert InvalidMuseumReserveConfig();
        if (museumReserveCount > 0 && museumReserveRecipient == address(0)) revert ZeroAddress();
        vaultMinted = true;

        uint8[8] memory vaultIds = [uint8(0), 1, 11, 25, 35, 43, 58, 74];
        uint256 splitStartIdx = 8 - uint256(museumReserveCount);
        for (uint256 i = 0; i < 8; ++i) {
            uint256 tid = vaultIds[i];
            tokenToCatalogId[tid] = uint8(tid);
            address recipient = i >= splitStartIdx ? museumReserveRecipient : vaultRecipient;
            _safeMint(recipient, tid);
        }
        emit VaultAndAnchorMinted(vaultRecipient);
        if (museumReserveCount > 0) {
            emit MuseumReserveAllocated(museumReserveRecipient, museumReserveCount);
        }
    }

    /// @notice Step 1 of anti-snipe free mint: prove allowlist eligibility & lock future blockhash.
    ///         Can also be re-called cleanly if a prior commit exceeded the 256-block window.
    function commitClaim(bytes32[] calldata merkleProof) external nonReentrant {
        if (!allowlistActive) revert MintNotActive();
        if (hasClaimed[msg.sender]) revert AlreadyClaimed();
        if (communityMinted >= COMMUNITY_SUPPLY) revert SoldOut();

        bytes32 leaf = keccak256(abi.encodePacked(msg.sender));
        if (!MerkleProof.verify(merkleProof, allowlistMerkleRoot, leaf)) revert InvalidProof();

        pendingCommitBlock[msg.sender] = block.number + 1;
        emit ClaimCommitted(msg.sender, block.number + 1);
    }

    /// @notice Step 2 (next block+): draw pseudo-random slot via future blockhash & mint full on-chain SVG.
    function executeClaim() external nonReentrant {
        if (!allowlistActive) revert MintNotActive();
        if (hasClaimed[msg.sender]) revert AlreadyClaimed();
        uint256 remaining = COMMUNITY_SUPPLY - communityMinted;
        if (remaining == 0) revert SoldOut();

        uint256 targetBlock = pendingCommitBlock[msg.sender];
        if (targetBlock == 0) revert NoCommitFound();
        if (block.number <= targetBlock) revert CommitTooRecent();
        bytes32 bh = blockhash(targetBlock);
        if (bh == bytes32(0)) revert CommitExpired();

        hasClaimed[msg.sender] = true;
        delete pendingCommitBlock[msg.sender];

        uint256 randIdx = uint256(keccak256(abi.encodePacked(bh, msg.sender, remaining))) % remaining;
        uint8 drawnCatalogId = _remainingPool[randIdx];
        _remainingPool[randIdx] = _remainingPool[remaining - 1];
        communityMinted++;

        uint256 tid = drawnCatalogId;
        tokenToCatalogId[tid] = drawnCatalogId;
        _safeMint(msg.sender, tid);

        emit CommunityMinted(msg.sender, tid, drawnCatalogId);
    }

    function setTransferValidator(address validator) external override onlyOwner {
        _setTransferValidator(validator);
    }

    /// @notice Owner emergency switch to permanently disconnect the validator before the 10-year sunset if needed.
    function renounceValidatorEarly() external onlyOwner {
        _renounceValidatorEarly();
    }

    function setAutomaticApprovalOfTransfersFromValidator(bool autoApprove) external onlyOwner {
        _setAutomaticApprovalOfTransfersFromValidator(autoApprove);
    }

    function setAllowlistRoot(bytes32 newRoot) external onlyOwner {
        allowlistMerkleRoot = newRoot;
        emit AllowlistRootUpdated(newRoot);
    }

    function setAllowlistActive(bool active) external onlyOwner {
        allowlistActive = active;
    }

    function updateRenderer(address newRenderer) external onlyOwner {
        if (metadataFrozen) revert MetadataLocked();
        if (newRenderer == address(0)) revert ZeroAddress();
        renderer = JusaCh1Renderer(newRenderer);
    }

    /// @notice Irreversibly locks renderer & artwork on-chain forever (Autoglyphs model).
    function freezeMetadata() external onlyOwner {
        metadataFrozen = true;
        emit MetadataFrozenPermanent();
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        if (_ownerOf(tokenId) == address(0)) revert NonExistentToken();
        return renderer.tokenURI(tokenId, tokenToCatalogId[tokenId]);
    }

    function totalSupply() public view returns (uint256) {
        return (vaultMinted ? 8 : 0) + communityMinted;
    }

    function supportsInterface(bytes4 interfaceId) public view override(ERC721CBase, ERC2981) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
