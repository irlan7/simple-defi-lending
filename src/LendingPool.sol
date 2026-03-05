// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract LendingPool {
    using SafeERC20 for IERC20;

    IERC20 public immutable TOKEN;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    uint256 public constant COLLATERAL_RATIO = 150;

    constructor(address _token) {
        TOKEN = IERC20(_token);
    }

    function deposit(uint256 amount) external {
        TOKEN.safeTransferFrom(msg.sender, address(this), amount);
        collateral[msg.sender] += amount;
    }

    function borrow(uint256 amount) external {
        uint256 totalDebt = debt[msg.sender] + amount;
        require(collateral[msg.sender] * 100 >= totalDebt * COLLATERAL_RATIO, "low collateral");
        
        debt[msg.sender] = totalDebt;
        TOKEN.safeTransfer(msg.sender, amount);
    }

    function repay(uint256 amount) external {
        TOKEN.safeTransferFrom(msg.sender, address(this), amount);
        debt[msg.sender] -= amount;
    }
}
