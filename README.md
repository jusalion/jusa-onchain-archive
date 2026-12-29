# JUSA (+) — Official Pure On-Chain SVG Archive (Base Mainnet)

> *"Quiet victory in every block (+)."*  
> **Official Flagship:** [https://jusalion.com](https://jusalion.com) · **Permanence & Proof:** [https://jusalion.com/permanence](https://jusalion.com/permanence) · **Security Policy:** [`SECURITY.md`](./SECURITY.md)

This repository publishes the **BaseScan & Sourcify Exact-Match verified smart contracts**, **Archival Charter v1.0**, **Archival Recovery Specification v1.0**, and **Zero-Approval Wallet Safety Specification** for **JUSA (+)** on **Base Mainnet (`Chain ID 8453`)**.

---

## 1. Verified Base Mainnet Smart Contracts (`3 / 3 Exact Match ✓`)

| Contract | Purpose | Address (Base `8453`) | Independent Verification |
|---|---|---|---|
| **`JusaCh1FirstLight`** | `ERC-721C` (`78` Hard Cap · `Commit → Execute` · `metadataFrozen = true`) | [`0x234BA88a5D1864b0eb0803466F97e3cD8c25Ff0f`](https://basescan.org/address/0x234BA88a5D1864b0eb0803466F97e3cD8c25Ff0f#code) | BaseScan Exact Match · Sourcify Exact Match · [`fullyonchain.art 100/100 (Tier 5)`](https://www.fullyonchain.art/scan/base/0x234BA88a5D1864b0eb0803466F97e3cD8c25Ff0f/1) |
| **`JusaCh1Renderer`** | Pure On-Chain SVG + Base64 JSON Renderer via 2 immutable `SSTORE2` chunks (`30,523 B`) | [`0x397F4BBA47729F2735194Cf92Fd20F82C9c3C455`](https://basescan.org/address/0x397F4BBA47729F2735194Cf92Fd20F82C9c3C455#code) | BaseScan Exact Match · Sourcify Exact Match |
| **`JusaStewardshipSplitter`** | Immutable `90:10` Stewardship Royalty Splitter (`ETH` & `ERC-20`) | [`0xA61Ea1BCb9a0edDff022f57563e7f78CB4b4B754`](https://basescan.org/address/0xA61Ea1BCb9a0edDff022f57563e7f78CB4b4B754#code) | BaseScan Exact Match · Sourcify Exact Match |
| **`Ch.0 Origin (#000)`** | Unlisted 1/1 3D Voxel Archetype (`49,812` blocks, `ERC-1155` Token #1) | [`0x80bbc6074021c51beb2e027f8119d2e9785deaaf`](https://basescan.org/address/0x80bbc6074021c51beb2e027f8119d2e9785deaaf) | [OpenSea Ch.0 Archive](https://opensea.io/collection/jusalion) |

- **Compiler & EVM Settings:** Solidity `v0.8.38+commit.1835d247` · Optimizer enabled (`200 runs`) · `cancun` EVM · MIT License (`contracts/`).
- **On-Chain Bytecode Geometry (`Zero IPFS`):** `14,114 B` Geometry chunk + `16,409 B` Catalog chunk = **`30,523 B` SSTORE2**. Calling `tokenURI(tokenId)` or `renderSvg(catalogId)` outputs complete self-contained `216×216` pixel SVG geometry directly from Base bytecode (`#000` `14,860 B` · 70 Standards `14,522 B` · 7 Rare Material Editions `14,731 B`).
- **Cryptographic Digests:**
  - `PROVENANCE_MERKLE_ROOT`: `0x8fba7c6f4706f817e65fac64a5208a8e489533faa9f5b20dc0c6ff25937dc7b9`
  - `ARCHIVAL_CHARTER_SHA256`: `0x86efcdaf6033751285a947b195741a9774dfaec2f3b7a6d4b1ee2254e77d09fe` ([`charter/JUSA_ARCHIVAL_CHARTER_v1_0.md`](./charter/JUSA_ARCHIVAL_CHARTER_v1_0.md))
  - Recovery Spec (`SHA-256`): `0xc509711f54ea95302035113b1a48c258948ec5e48019b22b9a5161303070da75` ([`charter/JUSA_ARCHIVAL_RECOVERY_SPEC_v1_0.md`](./charter/JUSA_ARCHIVAL_RECOVERY_SPEC_v1_0.md))

---

## 2. Philosophy · Seven Shades, Equal Dignity

Chapter 1 (`First Light`) holds an immutable **78 Hard Cap** (`1` `#000` Sanctuary Seal Anchor + `7` transparent Studio & Museum Vault editions + `70` Patron Grants at `0.00 ETH` opening January 27, 2027). Rather than ranking human skin tones by artificial scarcity, all seventy standard editions distribute evenly across **seven global shades** (ten works per shade, zero hierarchy), honoring equal human dignity directly in immutable bytecode.

---

## 3. 한국어 공식 온체인 검증 아카이브 안내 (Korean Official Summary)

- **공식 도메인 및 보존 증명:** [`https://jusalion.com`](https://jusalion.com) · [`https://jusalion.com/permanence`](https://jusalion.com/permanence)
- **프로젝트 구조:** Chapter 0(`49,812` 블록 3D 복셀 원형)을 `216×216` 정수 픽셀 그리드로 정밀 변환하여, IPFS나 외부 서버 없이 Base 메인넷 `SSTORE2` 바이트코드(`30,523 B`)에 78점 전량을 영구 저장한 순수 온체인 SVG 아트 아카이브입니다.
- **코드·보안 투명성:** 위 3대 메인넷 컨트랙트 전원은 BaseScan·Sourcify `Exact Match` 및 `fullyonchain.art` `100/100 (Tier 5)` 검증을 완료했으며, 홈페이지 사전 소장자 신청은 지갑 서명 `0건`, 홀더 확인 역시 자산 이동 승인을 요구하지 않는 무가스 읽기 전용 원칙([`SECURITY.md`](./SECURITY.md))으로 운영됩니다.

---

## 4. Official Presence Exclusively at `@jusalion`

- Website: [https://jusalion.com](https://jusalion.com) (`Zero Discord` · `Zero unsolicited DM links`)
- OpenSea Ch.1: [https://opensea.io/collection/jusa-first-light](https://opensea.io/collection/jusa-first-light) · Ch.0: [https://opensea.io/collection/jusalion](https://opensea.io/collection/jusalion)
- Farcaster: [https://farcaster.xyz/jusalion](https://farcaster.xyz/jusalion) · X: [https://x.com/jusalion](https://x.com/jusalion) · Instagram: [https://www.instagram.com/jusalion/](https://www.instagram.com/jusalion/) · Threads: [https://www.threads.com/@jusalion](https://www.threads.com/@jusalion) · Pinterest: [https://www.pinterest.com/jusalion/](https://www.pinterest.com/jusalion/)
- **Official Release (v1.0.0):** https://github.com/jusalion/jusa-onchain-archive/releases/tag/v1.0.0
- **Technical Architecture Essay (SSTORE2 & ERC-721C v5):** https://dev.to/jusalion/how-78-deterministic-216x216-svgs-live-inside-30523-bytes-of-base-sstore2-bytecode-zero-ipfs-25il
