# JUSA (+) — ARCHIVAL CHARTER (v1.0)

**Document Class:** Canonical Public Permanence, Collector Ownership & Creator Copyright Charter  
**Scope:** Chapter 0 (`#000 Origin`, Base `0x80bbc6074021c51beb2e027f8119d2e9785deaaf`) & Chapter 1 (`First Light`, `78` Hard Cap on Base + Ethereum L1 Canonical Hash Anchor)  
**Principle:** Quiet victory in every block (+).

## Article 1 — Pure On-Chain Existence (Zero External Dependency)

1. Every Chapter 1 artwork (`#000` Sanctuary Seal Anchor and `#001`–`#077` Editions, `78` pieces in total) is stored directly inside Base blockchain bytecode storage (`SSTORE2`, `30,523 bytes` across geometry and catalog chunks) as a deterministic `216×216` integer pixel grid SVG.
2. Chapter 1 relies on zero IPFS gateways, zero external web servers, zero external fonts, and zero mutable API endpoints to render its visual form or core attributes. As long as an Ethereum Virtual Machine node capable of reading Base state exists, every artwork renders intact.
3. Chapter 0 (`#000 Origin`, `49,812` blocks, `SHA-256: 5582d07fd6425bab2f2c2bb717983702d400811c3e226f6a5d6bb149d08b76e4`) is preserved as the single 1/1 unlisted 3D archetype (`ERC-1155` Token #1 on Base, Token #2 permanently burned) across triple-redundant archival storage and anchored by digest onto Ethereum Mainnet.

## Article 2 — Hard Cap, Equal Dignity & Non-Dilution

1. **Immutable Edition Ceiling:** Chapter 1 is permanently capped at `78` tokens (`1` Unlisted `#000` Anchor + `7` Transparent Vault Editions, including designated Museum Reserve pieces + `70` Community Free Mint Editions). Once sealed via `freezeMetadata()`, neither the creator nor any third party can alter a pixel, modify traits, or mint a `79th` token in Chapter 1.
2. **Chronicle Hierarchy:** Future chapters within the five-chapter JUSA chronicle (`Ch.0` through `Ch.5`) operate as distinct narrative and structural chapters (`Dual-State Reveal` and `Armor Up`). Breeding, biological mutation, serum burning, and unannounced supply inflation are permanently prohibited.
3. **Equal Dignity:** Across all seven tonal shades of Chapter 1, no shade carries artificial rarity superiority over another.

## Article 3 — Collector Token Autonomy, Smart Account Readiness & 10-Year Transfer Sunset

1. **Smart Account & Multisig Compatibility:** From day one, Chapter 1 supports direct peer-to-peer transfers, institutional multisig vaults (`Safe`), and account-abstraction smart wallets (`ERC-4337`), ensuring collectors can migrate smoothly as Ethereum and Base evolve toward next-generation and quantum-era account standards.
2. **Emergency & 10-Year Transfer-Validator Sunset:** While initial marketplace routing protects creator royalties via a curated operator whitelist, the contract includes an irreversible token-transfer liberation mechanism:
   - The contract owner may permanently disconnect the external transfer validator early (`renounceValidatorEarly()`) if an upstream validator vulnerability ever arises.
   - Exactly `3,650 days` (`10 years`) after deployment, `renounceValidatorAfterSunset()` becomes permissionlessly callable by anyone in the world, permanently retiring all smart-contract transfer validation rules and leaving Chapter 1 with unrestricted `ERC-721` token custody and transferability—even in the permanent absence of the creator.
   - Retiring smart-contract transfer validation removes technical transfer restrictions on the token only; it never alters, waives, or assigns creator copyright under Article 6.

## Article 4 — Dual-Chain Provenance & Phishing Immunity

1. **Ethereum L1 Canonical Anchor:** The master provenance fingerprints—Chapter 0 `SHA-256`, Chapter 1 `PROVENANCE_MERKLE_ROOT` (`0x8fba7c6f4706f817e65fac64a5208a8e489533faa9f5b20dc0c6ff25937dc7b9`), `SSTORE2` bytecode chunk digests, canonical Base contract addresses, the `SHA-256` digest of this Archival Charter, and the official static flagship website build digest—are sealed onto Ethereum Mainnet (`JusaL1ProvenanceAnchor`) and bound as immutable contract constants.
2. **Zero-Approval Safety Rule:** Outside of the collector's own mint transaction, official JUSA interfaces will never request asset-moving approvals (`setApprovalForAll` or `Permit`). Collector-only spaces use strictly gas-free, zero-permission read-only signatures (`personal_sign`) solely to confirm wallet ownership.

## Article 5 — Living Stewardship & Transparent Good Giving

1. **Immutable Art, Living Care:** While the artworks, supply ceiling, and intellectual property boundary remain permanently immutable, stewardship continues through ongoing monitoring of blockchain security and wallet standards, accompanied by clear public custody and migration guides.
2. **On-Chain 90:10 Stewardship Split:** Ten percent (`1,000 bps`) of the creator's own proceeds and secondary royalties is routed automatically on-chain via an immutable splitter contract to a public Good Giving reserve wallet, settled lawfully, and reported twice a year through the public Giving Log. Collecting or minting a JUSA artwork is an acquisition of digital art, never a charitable solicitation or tax-deductible donation.

## Article 6 — Token Ownership vs. Creator Copyright (Immutable Rights Boundary)

1. **Sovereign Token Ownership (Transferred to Collector):** Holding a JUSA token grants the verified holder sovereign, exclusive on-chain ownership of that specific digital token edition—including the unrestricted right to hold, safeguard, transfer, sell, and display that edition for personal, non-commercial purposes (such as personal profiles, private collections, and non-commercial gallery exhibitions) for as long as the token is held.
2. **Creator Copyright & IP Reservation (Permanently Retained by Creator):** All underlying copyrights, moral rights, trademarks, character archetypes, visual motifs (including the JUSA silhouette and `(+)` signature), narrative universe (`Ch.0`–`Ch.5`), and commercial reproduction, merchandising, derivative, or media rights remain **permanently and exclusively reserved by the creator** (`All Rights Reserved`; strictly non-`CC0`).
3. **Permanent Cryptographic Lock:** Neither token minting, secondary sale, nor activation of the 10-year transfer-validator sunset under Article 3 transfers, dilutes, or waives the creator's underlying intellectual property rights, nor permits third-party tokens, meme coins, unauthorized merchandise, or commercial derivatives. By sealing this Charter's `SHA-256` digest on Base (`JusaCh1FirstLight`) and Ethereum Mainnet (`JusaL1ProvenanceAnchor`), both the collector's sovereign token ownership and the creator's original copyright are permanently protected against retroactive alteration.
