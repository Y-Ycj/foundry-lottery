// SPDX-License-Identifier:MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {Raffle} from "src/Raffle.sol";
import {HelperConfig} from "script/HelperConfig.s.sol";
import {CreateSubscription, FundSubscription, AddConsumer} from "script/Interaction.s.sol";

contract DeployRaffle is Script {
    function run() public returns (Raffle, HelperConfig) {
        return deployRaffle();
    }

    function deployRaffle() public returns (Raffle, HelperConfig) {
        HelperConfig helperconfig = new HelperConfig();
        //local ->deploy mock ->get localconfig
        //sepolia -> get sepolia config
        HelperConfig.NetworkConfig memory config = helperconfig.getConfig();

        if (config.subscriptionId == 0) {
            //creat subscription
            CreateSubscription createSubscription = new CreateSubscription();
            (config.subscriptionId, config.vrfcoordinator) = createSubscription
                .createSubscription(config.vrfcoordinator, config.deployerKey);
            //fund subscription
            FundSubscription fundSubscription = new FundSubscription();
            fundSubscription.fundSubscription(
                config.vrfcoordinator,
                config.subscriptionId,
                config.link,
                config.deployerKey
            );
        }

        vm.startBroadcast();
        Raffle raffle = new Raffle(
            config.entranceFee,
            config.interval,
            config.vrfcoordinator,
            config.gasLane,
            config.subscriptionId,
            config.callbackGasLimit
        );
        vm.stopBroadcast();

        AddConsumer addConsumer = new AddConsumer();
        //don't need to broadcast
        addConsumer.addConsumer(
            address(raffle),
            config.vrfcoordinator,
            config.subscriptionId,
            config.deployerKey
        );

        return (raffle, helperconfig);
    }
}
