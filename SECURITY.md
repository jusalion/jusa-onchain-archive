# Security Policy · JUSA Wallet Safety & Zero-Approval Architecture

**Official Domain:** `https://jusalion.com` (`https://jusalion.com/permanence`)  
**Official Social Handle:** `@jusalion` (X · Instagram · Threads · Farcaster · Pinterest · OpenSea `JUSALION`)  
**Primary Network:** Base Mainnet (`Chain ID 8453`)

---

## 1. Zero-Approval Architecture (English)

`jusalion.com` is a pure static on-chain art archive hosted with strict Content Security Policy (`default-src 'self'`, `form-action 'none'`, zero external CDNs).

- **Zero Asset-Moving Approvals:** Official JUSA interfaces (`https://jusalion.com`) **never request `setApprovalForAll`, ERC-20 `approve`, or EIP-2612 `Permit` signatures**. Client-side `web3.js` blocks those selectors unconditionally (`assertZeroAssetApprovalTx`).
- **Zero-Signature Pre-Application:** Collector grant pre-application requires **0 wallet signatures** and **0 gas**. Applicants submit only their public `0x...` address via same-origin `/api/grant/apply`.
- **Gasless Read-Only Holder Check (`personal_sign` only):** Verified holder tools use strictly gasless, zero-permission `personal_sign` read-only verification (`eth_signTypedData` is disabled).
- **Seed Phrase Policy:** JUSA will **never** ask for recovery phrases, private keys, or screen shares.
- **Anti-Phishing Notice:** JUSA maintains **Zero Discord** and sends **zero unsolicited DM mint links**. All official updates and contracts resolve exclusively through `https://jusalion.com` and `@jusalion`.

## 2. 지갑 보안 및 자산 이동 승인 영구 배제 원칙 (한국어)

공식 아카이브 [`https://jusalion.com`](https://jusalion.com)은 엄격한 정적 CSP 보안 정책 아래 운영되며 지갑 자산 보호를 최우선 원칙으로 삼습니다.

- **자산 이동 승인 요구 0% (`Zero-Approval Pledge`):** `jusalion.com`은 `setApprovalForAll`, `approve`, `Permit` 등 토큰이나 자산의 이동 권한을 위임하는 트랜잭션 서명을 영구히 요청하지 않습니다.
- **무서명 사전 신청 (`0 Signatures`):** 사전 소장자 신청 단계에서는 어떠한 지갑 연결·서명·가스비도 요구하지 않으며, 공개 `0x` 지갑 주소만 동일 출처로 접수합니다.
- **읽기 전용 홀더 확인 (`personal_sign`):** 홀더 인증 기능이 열릴 때도 오직 가스비와 자산 권한이 없는 읽기 전용 `personal_sign` 서명만 사용합니다.
- **피싱 방지 안내:** JUSA는 공식 Discord 채널을 운영하지 않으며 DM으로 민팅 링크나 시드구문 입력을 절대 요청하지 않습니다.
