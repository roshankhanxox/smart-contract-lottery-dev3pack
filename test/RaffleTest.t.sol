// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console, Vm} from "forge-std/Test.sol";
import {Raffle} from "../src/Raffle.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";
import {
    VRFCoordinatorV2_5Mock
} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleTest is Test {
    Raffle public raffle;
    HelperConfig public helperConfig;

    uint256 entranceFee;
    uint256 interval;
    address vrfCoordinator;
    bytes32 gasLane;
    uint32 callbackGasLimit;

    address public PLAYER_ONE = makeAddr("playerOne");
    address public PLAYER_TWO = makeAddr("playerTwo");
    address public PLAYER_THREE = makeAddr("playerThree");

    uint256 public constant STARTING_BALANCE = 10 ether;

    function setUp() public {
        //get network config

        helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();

        entranceFee = config.entranceFee;
        interval = config.interval;
        vrfCoordinator = config.vrfCoordinator;
        gasLane = config.gasLane;
        callbackGasLimit = config.callbackGasLimit;

        uint256 subscriptionId = config.subscriptionId;

        if (block.chainid == 31337) {
            //deploy mocks
            VRFCoordinatorV2_5Mock vrfMock = VRFCoordinatorV2_5Mock(
                vrfCoordinator
            );
            subscriptionId = vrfMock.createSubscription();
            vrfMock.fundSubscription(subscriptionId, 100 ether);
        }

        raffle = new Raffle(
            entranceFee,
            interval,
            vrfCoordinator,
            gasLane,
            subscriptionId,
            callbackGasLimit
        );

        if (block.chainid == 31337) {
            VRFCoordinatorV2_5Mock(vrfCoordinator).addConsumer(
                subscriptionId,
                address(raffle)
            );
        }

        vm.deal(PLAYER_ONE, STARTING_BALANCE);
        vm.deal(PLAYER_TWO, STARTING_BALANCE);
        vm.deal(PLAYER_THREE, STARTING_BALANCE);
    }

    function testFullRaffleFlo() public {
        vm.prank(PLAYER_ONE);
        raffle.enterRaffle{value: entranceFee}();
        console.log("Player 1 entered");

        vm.prank(PLAYER_TWO);
        raffle.enterRaffle{value: entranceFee}();
        console.log("Player 2 entered");

        vm.prank(PLAYER_THREE);
        raffle.enterRaffle{value: entranceFee}();
        console.log("Player 3 entered");

        uint256 prizePool = entranceFee * 3;
        console.log("Prize pool:", prizePool);

        //check upkeepneeded

        (bool upKeepNeeded, ) = raffle.checkUpkeep("");
        assert(!upKeepNeeded);
        console.log("Upkeep not needed yet");

        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);

        console.log("time forwarded passed");

        console.log("\n=== CHECKING UPKEEP (ready now) ===");
        (upKeepNeeded, ) = raffle.checkUpkeep("");
        assert(upKeepNeeded);
        console.log("Upkeep needed OK");

        console.log("\n=== PERFORMING UPKEEP ===");

        // Record balances BEFORE performUpkeep
        uint256 player1BalanceBefore = PLAYER_ONE.balance; //10 -> 9 ->
        uint256 player2BalanceBefore = PLAYER_TWO.balance;

        // Perform upkeep (this will request random words from VRF)
        raffle.performUpkeep(""); //winner selected
        console.log("Random number requested from VRF");

        console.log("\n=== VRF FULFILLING RANDOMNESS ===");

        // The VRF mock assigns request IDs sequentially starting from 1
        // Since this is the first request, the request ID is 1
        uint256 requestId = 1;

        // Simulate VRF callback
        VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(
            requestId,
            address(raffle)
        );
        console.log("VRF responded with random number");

        console.log("\n=== VERIFYING WINNER ===");

        address winner;
        if (PLAYER_ONE.balance > player1BalanceBefore) {
            winner = PLAYER_ONE;
        } else if (PLAYER_TWO.balance > player2BalanceBefore) {
            winner = PLAYER_TWO;
        } else {
            winner = PLAYER_THREE;
        }

        console.log("Winner:", winner);
        console.log("Winner's new balance:", winner.balance);

        uint256 expectedBalance = STARTING_BALANCE - entranceFee + prizePool;
        assertEq(winner.balance, expectedBalance);

        assertEq(address(raffle).balance, 0);

        // Assert raffle is ready for next round
        (upKeepNeeded, ) = raffle.checkUpkeep("");
        assert(!upKeepNeeded);

        console.log(
            "\nSUCCESS: RAFFLE COMPLETE - Winner got",
            prizePool,
            "wei"
        );
    }
}
