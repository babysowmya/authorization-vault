// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IAuthorizationManager {
    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        bytes32 authId,
        bytes memory signature
    ) external returns (bool);
}

contract SecureVault {

    IAuthorizationManager public authManager;

    event Deposit(address indexed sender, uint256 amount);
    event Withdrawal(address indexed recipient, uint256 amount);

    constructor(address _authManager) {
        authManager = IAuthorizationManager(_authManager);
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(
        address recipient,
        uint256 amount,
        bytes32 authId,
        bytes memory signature
    ) external {

        require(address(this).balance >= amount, "Insufficient balance");

        bool valid = authManager.verifyAuthorization(
            address(this),
            recipient,
            amount,
            authId,
            signature
        );

        require(valid, "Authorization failed");

        payable(recipient).transfer(amount);

        emit Withdrawal(recipient, amount);
    }
}
