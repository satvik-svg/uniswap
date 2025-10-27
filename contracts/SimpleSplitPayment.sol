// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title SimpleSplitPayment
 * @notice Simple payment tracking contract for split payments
 * @dev Records payments made through the TomoSplit app
 */
contract SimpleSplitPayment {
    // Events
    event PaymentProcessed(
        address indexed from,
        address indexed to,
        uint256 amount,
        string groupId,
        string splitId,
        bytes32 indexed transactionId,
        uint256 timestamp
    );

    event DirectTransfer(
        address indexed from,
        address indexed to,
        uint256 amount,
        string groupId,
        string splitId,
        bytes32 indexed transactionId,
        uint256 timestamp
    );

    // Struct to store payment details
    struct PaymentInfo {
        address payer;
        address receiver;
        uint256 amount;
        string groupId;
        string splitId;
        uint256 timestamp;
        bool processed;
    }

    // Mapping of transaction ID to payment info
    mapping(bytes32 => PaymentInfo) public payments;
    
    // Mapping to track user payments by group
    mapping(address => mapping(string => uint256)) public userGroupPayments;
    
    // Total payments processed
    uint256 public totalPaymentsProcessed;
    
    /**
     * @notice Record a payment after Uniswap swap
     * @param to Receiver address
     * @param amount Amount paid
     * @param groupId Group identifier
     * @param splitId Split identifier
     */
    function recordSwapPayment(
        address to,
        uint256 amount,
        string memory groupId,
        string memory splitId
    ) external returns (bytes32) {
        require(to != address(0), "Invalid receiver address");
        require(msg.sender != to, "Cannot pay yourself");
        require(amount > 0, "Invalid amount");
        
        bytes32 txId = keccak256(abi.encodePacked(
            msg.sender,
            to,
            block.timestamp,
            groupId,
            splitId,
            block.number
        ));
        
        payments[txId] = PaymentInfo({
            payer: msg.sender,
            receiver: to,
            amount: amount,
            groupId: groupId,
            splitId: splitId,
            timestamp: block.timestamp,
            processed: true
        });
        
        userGroupPayments[msg.sender][groupId] += amount;
        totalPaymentsProcessed++;
        
        emit PaymentProcessed(
            msg.sender,
            to,
            amount,
            groupId,
            splitId,
            txId,
            block.timestamp
        );
        
        return txId;
    }
    
    /**
     * @notice Record a direct transfer payment
     * @param to Receiver address
     * @param groupId Group identifier
     * @param splitId Split identifier
     */
    function recordDirectPayment(
        address to,
        string memory groupId,
        string memory splitId
    ) external payable returns (bytes32) {
        require(to != address(0), "Invalid receiver address");
        require(msg.sender != to, "Cannot pay yourself");
        require(msg.value > 0, "Invalid amount");
        
        bytes32 txId = keccak256(abi.encodePacked(
            msg.sender,
            to,
            block.timestamp,
            groupId,
            splitId,
            block.number
        ));
        
        payments[txId] = PaymentInfo({
            payer: msg.sender,
            receiver: to,
            amount: msg.value,
            groupId: groupId,
            splitId: splitId,
            timestamp: block.timestamp,
            processed: true
        });
        
        userGroupPayments[msg.sender][groupId] += msg.value;
        totalPaymentsProcessed++;
        
        // Transfer ETH to receiver
        (bool success, ) = to.call{value: msg.value}("");
        require(success, "Transfer failed");
        
        emit DirectTransfer(
            msg.sender,
            to,
            msg.value,
            groupId,
            splitId,
            txId,
            block.timestamp
        );
        
        return txId;
    }
    
    /**
     * @notice Get payment info by transaction ID
     */
    function getPaymentInfo(bytes32 txId) external view returns (PaymentInfo memory) {
        return payments[txId];
    }
    
    /**
     * @notice Get total payments by user for a group
     */
    function getUserGroupPaymentTotal(address user, string memory groupId) 
        external 
        view 
        returns (uint256) 
    {
        return userGroupPayments[user][groupId];
    }
    
    /**
     * @notice Check if a payment exists
     */
    function paymentExists(bytes32 txId) external view returns (bool) {
        return payments[txId].payer != address(0);
    }
}
