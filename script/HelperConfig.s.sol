// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

import {Script} from "forge-std/Script.sol";
import {Raffle} from "../src/Raffle.sol";
import {
    VRFCoordinatorV2_5Mock
} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

abstract contract CodeConstants {
    uint256 public constant SEPOLIA_CHAIN_ID = 11155111;
    uint256 public constant LOCAL_CHAIN_ID = 31337;

    uint96 public constant BASE_FEE = 0.25 ether;
    uint96 public constant GAS_PRICE_LINK = 1e9; // 0.000
    int256 public constant LINK_WEI_PER_UNIT = 4e15;
}

contract HelperConfig is Script, CodeConstants {
    struct NetworkConfig {
        uint256 entranceFee;
        uint256 interval;
        address vrfCoordinator;
        bytes32 gasLane;
        uint256 subscriptionId;
        uint32 callbackGasLimit;
    }

    NetworkConfig public localConfig;

    mapping(uint256 => NetworkConfig) public networks;

    constructor() {
        networks[11155111] = getSepoliaConfig();
    }

    function getConfigByChainID(
        uint256 chainID
    ) public returns (NetworkConfig memory) {
        if (networks[chainID].vrfCoordinator != address(0)) {
            return networks[chainID];
        } else if (chainID == LOCAL_CHAIN_ID) {
            return getAnvilConfig();
        } else {
            revert("No network config found for the chain ID");
        }
    }

    function getSepoliaConfig() public returns (NetworkConfig memory) {
        return
            NetworkConfig({
                entranceFee: 0.001 ether,
                interval: 45, //45 secs
                vrfCoordinator: 0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B,
                gasLane: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
                subscriptionId: 122434556666666666666666, //add your subscription id here,
                callbackGasLimit: 100000
            });
    }

    function getConfig() public returns (NetworkConfig memory) {
        return getConfigByChainID(block.chainid);
    }

    function getAnvilConfig() public returns (NetworkConfig memory) {
        if (localConfig.vrfCoordinator != address(0)) {
            return localConfig;
        }

        vm.startBroadcast();
        VRFCoordinatorV2_5Mock vrfCoordinator = new VRFCoordinatorV2_5Mock(
            BASE_FEE,
            GAS_PRICE_LINK,
            LINK_WEI_PER_UNIT
        );

        vm.stopBroadcast();

        localConfig = NetworkConfig({
            entranceFee: 0.001 ether,
            interval: 45, //45 secs
            vrfCoordinator: address(vrfCoordinator),
            gasLane: 0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae,
            subscriptionId: 0,
            callbackGasLimit: 100000
        });

        return localConfig;
    }
}
