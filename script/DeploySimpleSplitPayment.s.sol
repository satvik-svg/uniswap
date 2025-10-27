// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../contracts/SimpleSplitPayment.sol";

contract DeploySimpleSplitPayment is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        SimpleSplitPayment paymentContract = new SimpleSplitPayment();
        
        console.log("SimpleSplitPayment deployed to:", address(paymentContract));
        
        vm.stopBroadcast();
    }
}
