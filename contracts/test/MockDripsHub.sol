// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../DripManager.sol";

contract MockDripsHub is IDripsHub {
    function receiveDrips(uint256 accountId, address token) external pure override returns (uint128) {
        return 100; // Mocked amount
    }
}
