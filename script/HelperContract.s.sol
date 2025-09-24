// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

contract HelperContract {
    struct TokenConfig {
        string tokenName;
        string tokenSymbol;
    }
    TokenConfig public  s_tokenConfig;
    constructor() {
        if (block.chainid == 11155111){
            s_tokenConfig = getEthTokenConfig();
        } else if (block.chainid == 31337){
            s_tokenConfig = getAnvilTokenConfig();
        }
    }

    function getEthTokenConfig() public pure returns (TokenConfig memory) {
        TokenConfig memory config = TokenConfig({
            tokenName: "Satyam",
            tokenSymbol: "SAT"
        });
        return config;
    }

    function getAnvilTokenConfig() public pure returns (TokenConfig memory) {
        TokenConfig memory config = TokenConfig({
            tokenName: "AnvilToken",
            tokenSymbol: "ATK"
        });
        return config;
    }


}