// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";


contract AuthorizationManager {

    using ECDSA for bytes32;

    address public owner;
    mapping(bytes32 => bool) public usedAuthorizations;

    event AuthorizationConsumed(bytes32 authId);

    constructor(address _owner) {
        owner = _owner;
    }

    function verifyAuthorization(
        address vault,
        address recipient,
        uint256 amount,
        bytes32 authId,
        bytes memory signature
    ) external returns (bool) {

        require(!usedAuthorizations[authId], "Authorization already used");

        bytes32 messageHash = keccak256(
            abi.encodePacked(block.chainid, vault, recipient, amount, authId)
        );

        bytes32 ethSignedMessage = MessageHashUtils.toEthSignedMessageHash(messageHash);

        address signer = ECDSA.recover(ethSignedMessage, signature);

        require(signer == owner, "Invalid signature");

        usedAuthorizations[authId] = true;

        emit AuthorizationConsumed(authId);

        return true;
    }
}
