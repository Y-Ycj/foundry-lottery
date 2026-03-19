//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {Vm} from "forge-std/Vm.sol";
import {DeployRaffle} from "script/DeployRaffle.s.sol";
import {Raffle} from "src/Raffle.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract Interraction is Test {
    Raffle raffle;
    HelperConfig helperconfig;

    uint256 entranceFee;
    uint256 interval;
    address vrfcoordinator;
    bytes32 gasLane;
    uint256 subscriptionId;
    uint32 callbackGasLimit;
    uint256 deployerKey;

    address public PLAYER1 = makeAddr("player1");
    address public PLAYER2 = makeAddr("player2");
    address public PLAYER3 = makeAddr("player3");
    uint256 public constant STARTING_PLAYER_BALANCE = 10 ether;

    function setUp() public {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperconfig) = deployer.run();
        HelperConfig.NetworkConfig memory config = helperconfig.getConfig();
        entranceFee = config.entranceFee;
        interval = config.interval;
        vrfcoordinator = config.vrfcoordinator;
        gasLane = config.gasLane;
        subscriptionId = config.subscriptionId;
        callbackGasLimit = config.callbackGasLimit;
        deployerKey = config.deployerKey;
    }

    function testInteraction_PlayersEnterRaffle() public {
        address[3] memory players = [PLAYER1, PLAYER2, PLAYER3];

        for (uint256 i = 0; i < players.length; i++) {
            hoax(players[i], STARTING_PLAYER_BALANCE);
            raffle.enterRaffle{value: entranceFee}();
        }

        uint256 startingTimeStamp = block.timestamp;
        uint256 prize = entranceFee * players.length;

        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);

        vm.recordLogs();
        raffle.performUpkeep("");
        Vm.Log[] memory entries = vm.getRecordedLogs();
        bytes32 requestId = entries[1].topics[1];
        VRFCoordinatorV2_5Mock(vrfcoordinator).fulfillRandomWords(
            uint256(requestId),
            address(raffle)
        );

        address recentWinner = raffle.getRecentWinner();
        assertTrue(
            recentWinner == PLAYER1 ||
                recentWinner == PLAYER2 ||
                recentWinner == PLAYER3
        );

        assertEq(uint256(raffle.getRaffleState()), 0);

        assertEq(raffle.getNumberOfPlayers(), 0);

        assertGt(raffle.getLastTimeStamp(), startingTimeStamp);

        if (recentWinner == PLAYER1) {
            assertEq(
                PLAYER1.balance,
                STARTING_PLAYER_BALANCE - entranceFee + prize
            );
            assertEq(PLAYER2.balance, STARTING_PLAYER_BALANCE - entranceFee);
            assertEq(PLAYER3.balance, STARTING_PLAYER_BALANCE - entranceFee);
        } else if (recentWinner == PLAYER2) {
            assertEq(PLAYER1.balance, STARTING_PLAYER_BALANCE - entranceFee);
            assertEq(
                PLAYER2.balance,
                STARTING_PLAYER_BALANCE - entranceFee + prize
            );
            assertEq(PLAYER3.balance, STARTING_PLAYER_BALANCE - entranceFee);
        } else {
            assertEq(PLAYER1.balance, STARTING_PLAYER_BALANCE - entranceFee);
            assertEq(PLAYER2.balance, STARTING_PLAYER_BALANCE - entranceFee);
            assertEq(
                PLAYER3.balance,
                STARTING_PLAYER_BALANCE - entranceFee + prize
            );
        }
    }
}
