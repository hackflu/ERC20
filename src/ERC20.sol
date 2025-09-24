// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract ERC20 {
    string private s_name;
    string private s_symbol;
    uint8 private constant DECIMALS = 18;
    uint256 private s_totalSupply;
    mapping(address => uint256) public balanceOf;
    address private immutable i_owner;
    mapping(address => mapping(address => uint256)) private allowance;

    uint256 public constant MINT_PRICE = 1 ether; // Price per mint call

    constructor(string memory name_, string memory symbol_) {
        i_owner = msg.sender;
        s_name = name_;
        s_symbol = symbol_;
    }

    modifier onlyOwner() {
        require(msg.sender == i_owner, "Not an owner");
        _;
    }

    modifier checkEther() {
        require(msg.value >= MINT_PRICE, "Pay at least 1 ETH to mint");
        _;
    }

    function name() public view returns (string memory) {
        return s_name;
    }

    function symbol() public view returns (string memory) {
        return s_symbol;
    }

    function decimals() public pure returns (uint8) {
        return DECIMALS;
    }

    function totalSupply() public view returns (uint256) {
        return s_totalSupply;
    }

    function getOwner() public view returns (address) {
        return i_owner;
    }

    function getAllowance(address _owner, address _spender) public view returns (uint256) {
        return allowance[_owner][_spender];
    }

    function mint(uint256 _amount) public payable checkEther returns (bool) {
        s_totalSupply += _amount;
        balanceOf[msg.sender] += _amount;
        return true;
    }

    function transfer(address _to, uint256 _value) public returns (bool) {
        require(balanceOf[msg.sender] >= _value, "Insufficient balance");
        balanceOf[msg.sender] -= _value;
        balanceOf[_to] += _value;
        return true;
    }

    function approve(address _spender, uint256 _value) public returns (bool) {
        require(_value > 0, "Amount must be > 0");
        require(balanceOf[msg.sender] >= _value, "Insufficient balance");
        allowance[msg.sender][_spender] = _value;
        return true;
    }

    function transferFrom(address _from, address _to, uint256 _value) public returns (bool) {
        require(balanceOf[_from] >= _value, "Insufficient balance");
        require(allowance[_from][msg.sender] >= _value, "Allowance exceeded");

        balanceOf[_from] -= _value;
        balanceOf[_to] += _value;
        allowance[_from][msg.sender] -= _value;
        return true;
    }

}
