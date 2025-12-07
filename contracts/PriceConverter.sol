// SPDX-License-Identifier: MIT

pragma solidity ^0.8.30;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    address internal constant ETHCA = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    function getPrice() internal view returns (uint256){
        AggregatorV3Interface priceFeed = AggregatorV3Interface(ETHCA);
        (,int256 price,,,) = priceFeed.latestRoundData();

        return uint256(price * 1e10);
    }

    function getConversationRate(uint256 ethAmount) internal view returns (uint256){
        uint256 ethPrice = getPrice();
    
        uint256 ethAmountInUSD = (ethPrice * ethAmount) / 1e18;
        
        return ethAmountInUSD;
    }

    function getVersion() internal view returns (uint256){
        return AggregatorV3Interface(ETHCA).version();
    }
}