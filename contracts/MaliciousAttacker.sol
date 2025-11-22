// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;
// pragma experimental ABIEncoderV2; // This is not needed for this version

// We will define the interfaces manually to avoid dependency issues
interface IVault {
    function flashLoan(
        address recipient,
        address[] calldata tokens,
        uint256[] calldata amounts,
        bytes calldata userData
    ) external;
}

interface IFlashLoanRecipient {
    function receiveFlashLoan(
        address[] memory tokens,
        uint256[] memory amounts,
        uint256[] memory feeAmounts,
        bytes memory userData
    ) external;
}

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function approve(address spender, uint256 amount) external returns (bool);
}

contract MaliciousAttacker is IFlashLoanRecipient {
    IVault public immutable vault;
    IERC20 public immutable DAI;
    address public owner;
    
    uint256 public profit;
    bool public attackExecuted;
    
    event FlashLoanReceived(uint256 amount, uint256 fee);
    event FlashLoanRepaid(uint256 profit);
    
    constructor(address _vault, address _dai) {
        vault = IVault(_vault);
        DAI = IERC20(_dai);
        owner = msg.sender;
    }
    
    function executeFlashLoan(uint256 loanAmount) external {
        require(msg.sender == owner, "Only owner");
        
        // We don't need to pre-approve here, the repayment happens inside receiveFlashLoan
        
        address[] memory tokens = new address[](1);
        tokens[0] = address(DAI);
        
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = loanAmount;
        
        // The magic solution: Correctly encoded empty userData for Balancer V2
        bytes memory userData = abi.encode(uint256(0)); // Simple encoding for 'Action.NO_OP'
        
        vault.flashLoan(address(this), tokens, amounts, userData);
    }
    
    function receiveFlashLoan(
        address[] memory tokens,
        uint256[] memory amounts,
        uint256[] memory feeAmounts,
        bytes memory userData
    ) external override {
        require(msg.sender == address(vault), "Unauthorized");
        require(!attackExecuted, "Attack already executed");
        
        attackExecuted = true;
        uint256 borrowedAmount = amounts[0];
        uint256 fee = feeAmounts[0];
        
        emit FlashLoanReceived(borrowedAmount, fee);
        
        // For this PoC, we immediately repay the loan.
        // A real attack would happen here.
        
        uint256 repaymentAmount = borrowedAmount + fee;
        DAI.approve(address(vault), repaymentAmount);
    DAI.transfer(address(vault), repaymentAmount);
        
        // Check for any remaining profit
        uint256 remainingBalance = DAI.balanceOf(address(this));
        if (remainingBalance > 0) {
            profit = remainingBalance;
            emit FlashLoanRepaid(profit);
        }
    }
    
    function withdrawProfits() external {
        require(msg.sender == owner, "Only owner");
        uint256 currentProfit = profit;
        profit = 0;
        if (currentProfit > 0) {
            DAI.transfer(owner, currentProfit);
        }
    }
    
    // Function to receive ETH for gas funding
    receive() external payable {}
}
