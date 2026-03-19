// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {HelperConfig, CodeConstants} from "script/HelperConfig.s.sol";
import {VRFCoordinatorV2PlusMock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2PlusMock.sol";
import {LinkToken} from "test/Mocks/LinkToken.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";

contract CreateSubscription is Script {
    function createSubscriptionUseConfig()
        public
        returns (uint256, address, uint256)
    {
        HelperConfig helperconfig = new HelperConfig();
        address vrfcoordinator = helperconfig.getConfig().vrfcoordinator;
        uint256 deployerKey = helperconfig.getConfig().deployerKey;
        (uint256 subId, ) = createSubscription(vrfcoordinator, deployerKey);
        return (subId, vrfcoordinator, deployerKey);
    }

    function createSubscription(
        address vrfcoordinator,
        uint256 deployerKey
    ) public returns (uint256, address) {
        console.log("Creating subscription on chain Id:", block.chainid);
        vm.startBroadcast(deployerKey);
        uint256 subId = VRFCoordinatorV2PlusMock(vrfcoordinator)
            .createSubscription();
        vm.stopBroadcast();

        console.log("Your sunbscription id is:", subId);
        console.log(
            "Please update your sunbscriptionId in the HelperConfig.s.sol"
        );
        return (subId, vrfcoordinator);
    }

    function run() external {
        createSubscriptionUseConfig();
    }
}

contract FundSubscription is Script, CodeConstants {
    uint96 constant FUND_AMOUNT = 3 ether; //3LINK

    function fundSubdcriptionWithConfig() public {
        HelperConfig helperconfig = new HelperConfig();
        address vrfcoordinator = helperconfig.getConfig().vrfcoordinator;
        uint256 subscriptionId = helperconfig.getConfig().subscriptionId;
        address linkToken = helperconfig.getConfig().link;
        uint256 deployerKey = helperconfig.getConfig().deployerKey;
        fundSubscription(
            vrfcoordinator,
            subscriptionId,
            linkToken,
            deployerKey
        );
    }

    function fundSubscription(
        address vrfcoordinator,
        uint256 subscriptionId,
        address linkToken,
        uint256 deployerKey
    ) public {
        console.log("Funding subscription:", subscriptionId);
        console.log("Using VRFCoordinator:", vrfcoordinator);
        console.log("On chain Id:", block.chainid);

        if (block.chainid == LOCAL_CHAIN_ID) {
            vm.startBroadcast(deployerKey);
            VRFCoordinatorV2PlusMock(vrfcoordinator).fundSubscription(
                subscriptionId,
                FUND_AMOUNT * 100
            );
            vm.stopBroadcast();
        } else {
            vm.startBroadcast(deployerKey);
            LinkToken(linkToken).transferAndCall(
                vrfcoordinator,
                FUND_AMOUNT,
                abi.encode(subscriptionId)
            );
            vm.stopBroadcast();
        }
    }

    function run() external {
        fundSubdcriptionWithConfig();
    }
}

contract AddConsumer is Script {
    function addConsumerUseConfig(address mostRecentlyDeployed) public {
        HelperConfig helperconfig = new HelperConfig();
        address vrfcoordinator = helperconfig.getConfig().vrfcoordinator;
        uint256 subId = helperconfig.getConfig().subscriptionId;
        uint256 deployerKey = helperconfig.getConfig().deployerKey;
        addConsumer(mostRecentlyDeployed, vrfcoordinator, subId, deployerKey);
    }

    function addConsumer(
        address contractToAddToVrf,
        address vrfcoordinator,
        uint256 subId,
        uint256 deployerKey
    ) public {
        console.log("Adding consumer contract:", contractToAddToVrf);
        console.log("To vrfcoordinator:", vrfcoordinator);
        console.log("On chain Id:", block.chainid);
        vm.startBroadcast(deployerKey);
        VRFCoordinatorV2PlusMock(vrfcoordinator).addConsumer(
            subId,
            contractToAddToVrf
        );
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
            "Raffle",
            block.chainid
        );
        addConsumerUseConfig(mostRecentlyDeployed);
    }
}
