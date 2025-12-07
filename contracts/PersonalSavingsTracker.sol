// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {PriceConverter} from "./PriceConverter.sol";

error CantWithdrawNotYourWallet();

contract PersonalSavingsTracker {
    using PriceConverter for uint256;

    constructor() {
        i_owner = msg.sender;
    }

    address public immutable i_owner;
    address[] public depositers;
    uint256 public totalDepositsInContract;
    uint256 public myMoneyTotal;

    mapping(address senderAddress => uint256 amountFunded)
        public addressToFunderBalance;

    mapping(address senderAddress => bool hasDeposited)
        public addressToHasDeposited;

    // uint256 public constant MINIMUMDEPOSIT = 5;
    uint256 public constant MINIMUMDEPOSIT = 5e18;

    function fund() public payable {
        address sender = msg.sender;
        uint256 amountSent = msg.value;

        require(
            msg.value.getConversationRate() >= MINIMUMDEPOSIT,
            "You need to fund more ETH!"
        );

        // require(amountSent >= MINIMUMDEPOSIT, "You need to fund more ETH!");

        if (!addressToHasDeposited[sender]) {
            addressToHasDeposited[sender] = true;
            depositers.push(sender);
        }

        addressToFunderBalance[sender] += amountSent;
        totalDepositsInContract += amountSent;
    }

    modifier ownerOnly() {
        require(msg.sender == i_owner);
        _;
    }

    function withdraw() public {
        address userAskingToWithdraw = msg.sender;
        uint256 userBalance = addressToFunderBalance[userAskingToWithdraw];

        require(userBalance > 0, "Can't withdraw zero balance!");

        addressToFunderBalance[userAskingToWithdraw] = 0;
        (bool sentSuccess, ) = payable(msg.sender).call{value: userBalance}("");
        totalDepositsInContract -= userBalance;

        require(sentSuccess, "Withdraw failed");
    }

    function getMyTotalMoney() public view returns (uint256) {
        return addressToFunderBalance[msg.sender];
    }

    function totalDeposit() public view ownerOnly returns (uint256) {
        return totalDepositsInContract;
    }
}
