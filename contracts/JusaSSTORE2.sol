// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title JusaSSTORE2
/// @notice Gas-efficient immutable data storage in contract bytecode (STOP-prefixed data contract).
library JusaSSTORE2 {
    error DeploymentFailed();
    error OutOfBounds();

    /// @dev Writes `data` into an immutable contract prefixed with 0x00 (STOP) so it cannot be executed.
    function write(bytes memory data) internal returns (address pointer) {
        bytes memory code = abi.encodePacked(
            // Initcode: PUSH2 (data.length + 1), DUP1, PUSH1 10 (offset 0x0a), PUSH0, CODECOPY, PUSH0, RETURN, STOP
            hex"61",
            uint16(data.length + 1),
            hex"80600a5f395ff300",
            data
        );
        assembly {
            pointer := create(0, add(code, 0x20), mload(code))
        }
        if (pointer == address(0)) revert DeploymentFailed();
    }

    /// @dev Reads `data` back from `pointer` starting after the leading 0x00 STOP byte.
    function read(address pointer) internal view returns (bytes memory data) {
        uint256 size;
        assembly {
            size := extcodesize(pointer)
        }
        if (size < 1) revert OutOfBounds();
        unchecked {
            size -= 1;
        }
        data = new bytes(size);
        assembly {
            extcodecopy(pointer, add(data, 0x20), 1, size)
        }
    }

    /// @dev Reads a slice [start, start + len) directly from bytecode without copying the whole blob.
    function readSlice(address pointer, uint256 start, uint256 len) internal view returns (bytes memory data) {
        uint256 codeSize;
        assembly {
            codeSize := extcodesize(pointer)
        }
        if (start + len + 1 > codeSize) revert OutOfBounds();
        data = new bytes(len);
        assembly {
            extcodecopy(pointer, add(data, 0x20), add(start, 1), len)
        }
    }
}
