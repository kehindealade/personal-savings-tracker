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

        depositers.push(sender);
        addressToFunderBalance[sender] += amountSent;
    }

    function totalDeposit() public ownerOnly {
        for (
            uint256 currentIndex = 0;
            currentIndex < depositers.length;
            currentIndex++
        ) {
            address currentFunder = depositers[currentIndex];
            totalDepositsInContract += addressToFunderBalance[currentFunder];
        }
    }

    modifier ownerOnly() {
        require(msg.sender == i_owner);
        _;
    }

    function withdraw() public {
        address userToWithdraw;
        address userAskingToWithdraw = msg.sender;
        uint256 userBalance;

        for (
            uint256 currentIndex = 0;
            currentIndex < depositers.length;
            currentIndex++
        ) {
            address currentFunder = depositers[currentIndex];

            if (currentFunder == userAskingToWithdraw) {
                userToWithdraw = currentFunder;

                userBalance = addressToFunderBalance[currentFunder];
                (bool sentSuccess, ) = payable(userToWithdraw).call{
                    value: userBalance
                }("");

                addressToFunderBalance[currentFunder] = 0;

                require(sentSuccess, "Cannot withdraw");
            }
        }

        require(userToWithdraw != address(0), CantWithdrawNotYourWallet());
    }

    function getMyTotalMoney() public {
        for (
            uint256 currentIndex = 0;
            currentIndex < depositers.length;
            currentIndex++
        ) {
            if (msg.sender == depositers[currentIndex]) {
                myMoneyTotal = uint256(
                    addressToFunderBalance[depositers[currentIndex]]
                );
                return;
            }
        }

        revert("You didn't save in this contract");
    }
}
