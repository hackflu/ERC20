    // SPDX-License-Identifier: MIT
    pragma solidity  ^0.8.17;

    import {Script , console} from "forge-std/Script.sol";
    import {ERC20} from "../src/ERC20.sol";
    import {HelperContract} from "./HelperContract.s.sol";
    contract ERC20Script is Script{
        ERC20 public s_token;
        HelperContract public s_helperContract;
        function run() external {
            s_helperContract = new HelperContract();
            (string memory name, string memory symbol) = s_helperContract.s_tokenConfig();
            vm.startBroadcast();
            s_token = new ERC20(name,symbol);
            vm.stopBroadcast();
        }


        
    }