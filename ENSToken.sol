// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

contract ENSToken {
    // ============================================
    // STEPS 4-5: State Variables
    // ============================================
    uint256 private totalSupply = 10000;
    uint256 private maxSupply = 21000000;
    
    // ============================================
    // STEP 9: Owner Address
    // ============================================
    address public owner=0x7104a014aEf1699Bc78A9c848E094a497F690998;
    
    // ============================================
    // STEP 13: Event for Total Supply Changes
    // ============================================
    event SupplyChanged(uint256 newSupply);
    
    // ============================================
    // STEP 14: Balances Mapping
    // Answer: Mapping is the best data structure
    // ============================================
    mapping(address => uint256) public balances;
    
    // ============================================
    // STEP 18: Transfer Event
    // ============================================
    event Transfer(address indexed from, address indexed to, uint256 amount);
    
    // ============================================
    // STEP 19: Payment Struct
    // ============================================
    struct Payment {
        uint256 amount;
        address recipient;
    }
    
    // ============================================
    // STEP 20: Payment History Mapping
    // Maps user address to their array of payments
    // ============================================
    mapping(address => Payment[]) public paymentHistory;
    
    // ============================================
    // STEP 12: Constructor - Set Owner and Initial Balance
    // STEP 16: Give all totalSupply to owner
    // ============================================
    constructor() {
        owner = msg.sender;
        balances[owner] = totalSupply; // Give all tokens to owner initially
    }
    
    // ============================================
    // STEP 10: Modifier - Only Owner
    // ============================================
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can execute this function");
        _;
    }
    
    // ============================================
    // STEP 6: Public Function - Get Total Supply
    // ============================================
    function getTotalSupply() public view returns (uint256) {
        return totalSupply;
    }
    
    // ============================================
    // STEP 7: Public Function - Get Max Supply
    // ============================================
    function getMaxSupply() public view returns (uint256) {
        return maxSupply;
    }
    
    // ============================================
    // STEP 8 & 11: Increase Total Supply (Owner Only)
    // Made public with onlyOwner modifier
    // ============================================
    function increaseTotalSupply() public onlyOwner {
        require(totalSupply + 1000 <= maxSupply, "Cannot exceed max supply");
        totalSupply += 1000;
        balances[owner] += 1000; // New tokens go to owner
        emit SupplyChanged(totalSupply); // Emit event when supply changes
    }
    
    // ============================================
    // STEP 17: Transfer Function
    // ============================================
    /**
     * @dev Transfer tokens to another address
     * @param amount The number of tokens to transfer
     * @param recipient The address to receive the tokens
     * 
     * Q: Why don't we need the sender's address?
     * A: Because msg.sender automatically provides the caller's address!
     *    This is more secure because users can only transfer their own tokens.
     * 
     * Q: What would be the implication of having sender's address as parameter?
     * A: MAJOR SECURITY RISK! Anyone could transfer anyone else's tokens by
     *    just passing their address. This would allow theft of all tokens!
     */
    function transfer(uint256 amount, address recipient) public {
        // Validation checks
        require(recipient != address(0), "Cannot transfer to zero address");
        require(balances[msg.sender] >= amount, "Insufficient balance");
        require(amount > 0, "Amount must be greater than 0");
        
        // Update balances
        balances[msg.sender] -= amount;
        balances[recipient] += amount;
        
        // STEP 18: Emit transfer event
        emit Transfer(msg.sender, recipient, amount);
        
        // STEP 19-20: Record payment in history
        paymentHistory[msg.sender].push(Payment({
            amount: amount,
            recipient: recipient
        }));
    }
    
    // ============================================
    // ADDITIONAL HELPER FUNCTIONS
    // ============================================
    
    /**
     * @dev Get the balance of any address
     * Note: balances is already public (STEP 15a), so this is optional
     * but shows the second way to access data
     */
    function getBalance(address account) public view returns (uint256) {
        return balances[account];
    }
    
    /**
     * @dev Get payment history for a user
     * @param user The address to query
     * @return Array of Payment structs
     */
    function getPaymentHistory(address user) public view returns (Payment[] memory) {
        return paymentHistory[user];
    }
    
    /**
     * @dev Get the number of payments a user has made
     */
    function getPaymentCount(address user) public view returns (uint256) {
        return paymentHistory[user].length;
    }
    
    /**
     * @dev Get a specific payment by index
     */
    function getPayment(address user, uint256 index) public view returns (uint256, address) {
        require(index < paymentHistory[user].length, "Payment index out of bounds");
        Payment memory payment = paymentHistory[user][index];
        return (payment.amount, payment.recipient);
    }
}

