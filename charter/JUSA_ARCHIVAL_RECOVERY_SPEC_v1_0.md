# JUSA (+) — ARCHIVAL RECOVERY SPECIFICATION (v1.0)

**Purpose:** Step-by-step independent recovery and verification manual allowing any collector, museum registrar, or future archivist to extract, render, and authenticate every JUSA artwork—even if all JUSA websites, marketplaces, and third-party servers cease to exist.

## 1. Canonical Provenance Constants

- **Chapter 0 (`#000 Origin` 3D Archetype — Base Mainnet):**
  - Contract (`ERC-1155`): `0x80bbc6074021c51beb2e027f8119d2e9785deaaf` (`Token #1`, `1/1` Unlisted; `Token #2` permanently burned)
  - Master PNG Size & Digest: `1,162,381 bytes` · `SHA-256: 5582d07fd6425bab2f2c2bb717983702d400811c3e226f6a5d6bb149d08b76e4`
  - Archival Content Identifier: `bafybeigvqfpv3cgvno5fwupt5lvffogdviwrroiimjf6o47s2ryxvr4szm`
- **Chapter 1 (`First Light` Pure On-Chain 2D Editions — Base Mainnet):**
  - Edition Ceiling: `78` Hard Cap (`Token #0/#1` Sanctuary Seal Anchor + `77` Editions)
  - On-Chain Storage: `SSTORE2` 2-Chunk Bytecode (`14,114 B` Geometry + `16,409 B` Catalog = `30,523 B`)
  - `PROVENANCE_MERKLE_ROOT`: `0x8fba7c6f4706f817e65fac64a5208a8e489533faa9f5b20dc0c6ff25937dc7b9`

## 2. Method A — 3-Click Browser Recovery (No Tools Required)

1. Open any Base block explorer (such as Basescan) and navigate to the verified `JusaCh1FirstLight` contract address, then select **Contract → Read Contract**.
2. Call `tokenURI(tokenId)` with your edition number. The blockchain directly returns a `data:application/json;base64,...` string without contacting any external server.
3. Paste that full `data:application/json;base64,...` string into any web browser's address bar to read the JSON metadata, then copy the `image` field (`data:image/svg+xml;base64,...`) into the address bar and save the page as `JUSA_<id>.svg`. Your `216×216` pure SVG artwork is now recovered bit-for-bit on your local disk.

## 3. Method B — Direct RPC Command-Line Recovery (Zero Explorer Needed)

If block explorers are unavailable, query any public or self-hosted Base RPC node directly using `cast` (Foundry) and standard POSIX tools (`python3`):

```bash
# 1. Query tokenURI directly from any Base RPC endpoint
RAW_URI=$(cast call <JUSA_CH1_CONTRACT_ADDRESS> "tokenURI(uint256)(string)" <TOKEN_ID> --rpc-url https://mainnet.base.org)

# 2. Decode JSON metadata and extract the pure SVG file locally
python3 - "$RAW_URI" <<'PY'
import base64, json, sys
uri = sys.argv[1].strip().strip('"')
b64_json = uri.split("data:application/json;base64,", 1)[1]
meta = json.loads(base64.b64decode(b64_json).decode("utf-8"))
svg_b64 = meta["image"].split("data:image/svg+xml;base64,", 1)[1]
svg_bytes = base64.b64decode(svg_b64)
out_name = f"{meta['name'].replace(' ', '_').replace('#', '')}.svg"
open(out_name, "wb").write(svg_bytes)
print("Recovered:", out_name, len(svg_bytes), "bytes")
PY
```

## 4. Method C — Offline Fingerprint Verification (`SHA-256` & Ethereum L1 Anchor)

1. **Local Digest Check (Works Offline):**
   - macOS / Linux terminal: `shasum -a 256 <filename>`
   - Windows PowerShell: `Get-FileHash <filename> -Algorithm SHA256`
   - Browser offline verifier: Open a saved local copy of `permanence.html` and drop the file into the built-in `SubtleCrypto` verifier.
2. **Ethereum L1 Anchor Cross-Check:**
   - Query `JusaL1ProvenanceAnchor` on Ethereum Mainnet and confirm that `ch0OriginSha256`, `ch1ProvenanceMerkleRoot`, `archivalCharterSha256`, and `websiteBuildSha256` match your local values.
3. **10-Year Unconditional Freedom Invocation:**
   - Anytime after `VALIDATOR_SUNSET_TIMESTAMP` (`deployment + 3,650 days`), any holder or archivist may call `renounceValidatorAfterSunset()` on `JusaCh1FirstLight` to permanently convert all `78` tokens into unconditional, validator-free `ERC-721` ownership.
