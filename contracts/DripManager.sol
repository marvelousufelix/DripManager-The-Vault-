// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IDripsHub
 * @notice Minimal interface for the Drips Protocol Hub.
 */
interface IDripsHub {
    function receiveDrips(uint256 accountId, address token) external returns (uint128 received);
}

/**
 * @title DripManager
 * @notice The financial gateway for Tidal Waves. 
 * Acts as an adapter that holds the project's unique DripsID and harvests streaming funds.
 */
contract DripManager {
    IDripsHub public immutable hub;
    uint256 public immutable dripAccountId;
    address public admin;
    address public tidalDistributor;

    event FundsHarvested(address indexed token, uint256 amount);
    event TidalDistributorUpdated(address indexed newDistributor);

    error OnlyAdmin();
    error OnlyTidalDistributor();

    modifier regulatory() {
        if (msg.sender != admin) revert OnlyAdmin();
        _;
    }

    constructor(address _hub, uint256 _id) {
        hub = IDripsHub(_hub);
        dripAccountId = _id;
        admin = msg.sender;
    }

    /**
     * @notice Pulls streaming funds from Drips into this contract's liquid balance.
     * @param token The address of the token to harvest.
     * @return received The amount of tokens received from Drips.
     */
    function harvestStreamingFunds(address token) external returns (uint256 received) {
        received = hub.receiveDrips(dripAccountId, token);
        emit FundsHarvested(token, received);
    }

    /**
     * @notice Sets the authorized TidalDistributor contract.
     * @param _distributor The address of the TidalDistributor.
     */
    function setTidalDistributor(address _distributor) external regulatory {
        tidalDistributor = _distributor;
        emit TidalDistributorUpdated(_distributor);
    }

    /**
     * @notice Transfers harvested funds to the TidalDistributor.
     * @dev Only the authorized TidalDistributor can call this.
     * @param token The token to withdraw.
     * @param amount The amount to withdraw.
     */
    function withdrawToDistributor(address token, uint256 amount) external {
        if (msg.sender != tidalDistributor) revert OnlyTidalDistributor();
        
        // Transfer logic here
        // Using low-level call or SafeERC20 is recommended in production
        (bool success, ) = token.call(abi.encodeWithSignature("transfer(address,uint256)", tidalDistributor, amount));
        require(success, "Transfer failed");
    }

    /**
     * @notice Transfers ownership of the admin role.
     * @param newAdmin The address of the new admin.
     */
    function transferAdmin(address newAdmin) external regulatory {
        admin = newAdmin;
    }
}
