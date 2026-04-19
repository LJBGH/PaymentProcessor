// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.29 <0.9.0;

import { BaseScript } from "./Base.s.sol";
import {PaymentProcessor} from "../src/PaymentProcessor.sol";
/// @dev See the Solidity Scripting tutorial: https://book.getfoundry.sh/guides/scripting-with-solidity
contract Deploy is BaseScript {
    function run() public broadcast returns (PaymentProcessor paymentProcessor) {
        paymentProcessor = new PaymentProcessor();
    }
}
