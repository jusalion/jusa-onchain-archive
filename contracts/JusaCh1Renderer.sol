// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {JusaSSTORE2} from "./JusaSSTORE2.sol";
import {JusaBase64} from "./JusaBase64.sol";

/// @title JusaCh1Renderer
/// @notice 100% Full On-Chain SVG + JSON Metadata Renderer for JUSA Ch.1 (Token #0 Anchor + #001..#077).
/// @dev Zero external API or IPFS dependency. Reads 2 immutable SSTORE2 pointers (< 24KB each).
contract JusaCh1Renderer {
    address public immutable geometryPtr;
    address public immutable catalogPtr;

    bytes16 private constant HEX_CHARS = "0123456789abcdef";

    error InvalidCatalogId();

    constructor(bytes memory geometryChunk, bytes memory catalogChunk) {
        geometryPtr = JusaSSTORE2.write(geometryChunk);
        catalogPtr = JusaSSTORE2.write(catalogChunk);
    }

    function renderSvg(uint8 catalogId) public view returns (string memory) {
        if (catalogId > 77) revert InvalidCatalogId();

        bytes memory slot = JusaSSTORE2.readSlice(catalogPtr, 1 + uint256(catalogId) * 60, 60);
        bytes memory geom = JusaSSTORE2.read(geometryPtr);
        string[17] memory paths = _unpackPaths(geom);

        uint8 flags = uint8(slot[48]);
        bytes memory head = abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 216 216" shape-rendering="crispEdges"><rect width="216" height="216" fill="',
            _rgbHex(slot, 0),
            '"/>'
        );
        bytes memory body = abi.encodePacked(
            _pack3(slot, 3, paths, 0),
            _pack3(slot, 12, paths, 3),
            _pack3(slot, 21, paths, 6),
            _pack3(slot, 30, paths, 9),
            _pack3(slot, 39, paths, 12)
        );

        bytes memory tail = ((flags & 2) != 0)
            ? abi.encodePacked('<path fill="', _rgbHex(slot, 36), '" d="', paths[16], '"/><path fill="#60a5fa" d="M198 16h2v2h-2z"/>')
            : bytes("");

        if ((flags & 1) != 0) {
            tail = abi.encodePacked(
                tail,
                '<path fill="#ffffff" opacity="0" d="',
                paths[15],
                '"><animate attributeName="opacity" values="0;0;0.85;0;0" keyTimes="0;0.6;0.7;0.8;1" dur="3s" repeatCount="indefinite"/></path>'
            );
        }

        return string(abi.encodePacked(head, body, tail, "</svg>"));
    }

    function _pack3(
        bytes memory slot,
        uint256 offset,
        string[17] memory paths,
        uint256 pIdx
    ) internal pure returns (bytes memory) {
        return abi.encodePacked(
            '<path fill="', _rgbHex(slot, offset), '" d="', paths[pIdx], '"/>',
            '<path fill="', _rgbHex(slot, offset + 3), '" d="', paths[pIdx + 1], '"/>',
            '<path fill="', _rgbHex(slot, offset + 6), '" d="', paths[pIdx + 2], '"/>'
        );
    }

    function tokenURI(uint256 tokenId, uint8 catalogId) external view returns (string memory) {
        if (catalogId > 77) revert InvalidCatalogId();

        bytes memory slot = JusaSSTORE2.readSlice(catalogPtr, 1 + uint256(catalogId) * 60, 60);
        uint256 strTableStart = 1 + 78 * 60;
        uint256 catSize;
        address cPtr = catalogPtr;
        assembly {
            catSize := extcodesize(cPtr)
        }
        bytes memory strBlob = JusaSSTORE2.readSlice(cPtr, strTableStart, (catSize - 1) - strTableStart);

        uint8 flags = uint8(slot[48]);
        string memory nameStr = _getString(strBlob, uint8(slot[49]));
        string memory descStr = _getString(strBlob, uint8(slot[50]));
        string memory attrJson = _buildAttributesJson(strBlob, slot, flags, tokenId, catalogId);

        string memory svgB64 = JusaBase64.encode(bytes(renderSvg(catalogId)));
        bytes memory json = abi.encodePacked(
            '{"name":"',
            nameStr,
            '","description":"',
            descStr,
            '","external_url":"https://x.com/jusalion","image":"data:image/svg+xml;base64,',
            svgB64,
            '","attributes":[',
            attrJson,
            "]}"
        );
        return string(abi.encodePacked("data:application/json;base64,", JusaBase64.encode(json)));
    }

    function _buildAttributesJson(
        bytes memory strBlob,
        bytes memory slot,
        uint8 flags,
        uint256 /* tokenId */,
        uint8 catalogId
    ) internal pure returns (string memory) {
        string memory sChap = _getString(strBlob, uint8(slot[51]));
        string memory sTier = _getString(strBlob, uint8(slot[52]));
        string memory sPool = _getString(strBlob, uint8(slot[53]));
        string memory sSubj = _getString(strBlob, uint8(slot[54]));
        string memory sBg = _getString(strBlob, uint8(slot[55]));
        string memory sMane = _getString(strBlob, uint8(slot[56]));
        string memory sApp = _getString(strBlob, uint8(slot[57]));
        string memory sGem = _getString(strBlob, uint8(slot[58]));
        string memory sGlint = _getString(strBlob, uint8(slot[59]));

        string memory poolKey = (catalogId == 0) ? "Grid Format" : "Allocation Pool";
        string memory subjKey = (catalogId >= 71 && (flags & 4) != 0) ? "Material" : "Skin Shade";

        bytes memory out = abi.encodePacked(
            '{"trait_type":"Chapter","value":"', sChap, '"},',
            '{"trait_type":"Edition Tier","value":"', sTier, '"}'
        );
        if (bytes(sPool).length > 0) {
            out = abi.encodePacked(out, ',{"trait_type":"', poolKey, '","value":"', sPool, '"}');
        }
        out = abi.encodePacked(
            out,
            ',{"trait_type":"', subjKey, '","value":"', sSubj, '"}',
            ',{"trait_type":"Backdrop","value":"', sBg, '"}'
        );
        if (bytes(sMane).length > 0) {
            out = abi.encodePacked(out, ',{"trait_type":"Mane","value":"', sMane, '"}');
        }
        if (bytes(sApp).length > 0) {
            out = abi.encodePacked(out, ',{"trait_type":"Apparel","value":"', sApp, '"}');
        }
        out = abi.encodePacked(
            out,
            ',{"trait_type":"Gem (+)","value":"', sGem, '"}',
            ',{"trait_type":"Glint","value":"', sGlint, '"}'
        );
        return string(out);
    }

    function _unpackPaths(bytes memory geom) internal pure returns (string[17] memory paths) {
        uint256 pos = 0;
        for (uint256 i = 0; i < 17; ++i) {
            uint256 ln = (uint256(uint8(geom[pos])) << 8) | uint256(uint8(geom[pos + 1]));
            pos += 2;
            bytes memory seg = new bytes(ln);
            assembly {
                mcopy(add(seg, 0x20), add(add(geom, 0x20), pos), ln)
            }
            paths[i] = string(seg);
            pos += ln;
        }
    }

    function _getString(bytes memory strBlob, uint8 targetIdx) internal pure returns (string memory) {
        uint256 pos = 2; // skip uint16 count
        for (uint256 i = 0; i < targetIdx; ++i) {
            uint256 ln = (uint256(uint8(strBlob[pos])) << 8) | uint256(uint8(strBlob[pos + 1]));
            pos += 2 + ln;
        }
        uint256 tLen = (uint256(uint8(strBlob[pos])) << 8) | uint256(uint8(strBlob[pos + 1]));
        pos += 2;
        bytes memory s = new bytes(tLen);
        assembly {
            mcopy(add(s, 0x20), add(add(strBlob, 0x20), pos), tLen)
        }
        return string(s);
    }

    function _rgbHex(bytes memory slot, uint256 off) internal pure returns (string memory) {
        bytes memory buf = new bytes(7);
        buf[0] = "#";
        for (uint256 i = 0; i < 3; ++i) {
            uint8 v = uint8(slot[off + i]);
            buf[1 + i * 2] = HEX_CHARS[v >> 4];
            buf[2 + i * 2] = HEX_CHARS[v & 0x0f];
        }
        return string(buf);
    }
}
