// SPDX-License-Identifier: MIT

pragma solidity ^0.8.17;
import {Script , console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {ERC20} from "../src/ERC20.sol";

contract Deploy is Script{
    ERC20 public s_token;
    function run() external returns(ERC20){
        vm.startBroadcast();
        s_token = new ERC20("Satyam","SAT");
        vm.stopBroadcast();
        return s_token;
    }
}
contract Mint is Script{
    
    function _mint(address tokenAddress) internal {
        ERC20 token = ERC20(tokenAddress);
        vm.startBroadcast();
        bool status = token.mint{value: 1 ether}(1000);
        vm.stopBroadcast();
        console.log(tokenAddress , " is the token address");
        console.log(token.getOwner() , " is the owner address");
        require(status , "Not sufficient");
        console.log("Minted 1000 tokens to %s", msg.sender);
        console.log("Total Supply is %s", token.totalSupply());
    }
    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("ERC20", block.chainid);
        console.log("Funding contract at %s", mostRecentlyDeployed);
        _mint(mostRecentlyDeployed);
    }
}

contract Transfer is Script{
    function _transfer(address tokenAddress) internal {
        ERC20 token = ERC20(tokenAddress);
        vm.startBroadcast();
        address to = makeAddr("toAddress");
        bool status = token.transfer(to, 500);
        vm.stopBroadcast();
        require(status , "Transfer Failed");
        console.log("Transferred 500 tokens to %s", to);
        console.log("Total Supply is %s", token.totalSupply());
    }
    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("ERC20", block.chainid);
        console.log("Funding contract at %s", mostRecentlyDeployed);            
        _transfer(mostRecentlyDeployed);
    }
}

contract TransferFrom is Script{
    
    function _transferFrom(address tokenAddress) internal {
        ERC20 token = ERC20(tokenAddress);
        
        // Create test addresses
        address user = makeAddr("user");
        address to = makeAddr("toAddress");
        
        console.log("User address:", user);
        console.log("To address:", to);
        console.log("Broadcaster:", msg.sender);
        
        // Check initial balances
        console.log("Initial broadcaster balance:", token.balanceOf(msg.sender));
        console.log("Initial user balance:", token.balanceOf(user));
        console.log("Initial to balance:", token.balanceOf(to));
        
        vm.startBroadcast();
        
        // Step 1: Give user some tokens (assuming broadcaster has tokens from minting)
        bool transferToUser = token.transfer(user, 500);
        require(transferToUser, "Transfer to user failed");
        console.log("Transferred 500 tokens to user");
        
        vm.stopBroadcast();
        
        // Step 2: User approves 'to' to spend their tokens
        vm.startBroadcast(user);
        bool status1 = token.approve(to, 300);
        require(status1, "Approve Failed");
        console.log("User approved 'to' for 300 tokens");
        vm.stopBroadcast();
        
        // Step 3: 'to' uses transferFrom to move tokens from user to themselves
        vm.startBroadcast(to);
        bool status = token.transferFrom(user, to, 200);
        require(status, "Transfer From Failed");
        vm.stopBroadcast();
        
        console.log("Transferred 200 tokens from", user, "to", to);
        console.log("Final user balance:", token.balanceOf(user));
        console.log("Final to balance:", token.balanceOf(to));
        console.log("Total Supply:", token.totalSupply());
    }
    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("ERC20", block.chainid);
        console.log("Funding contract at %s", mostRecentlyDeployed);            
        _transferFrom(mostRecentlyDeployed);
    }
}