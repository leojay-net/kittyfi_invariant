// SPDX-License-Identifier: MIT

pragma solidity 0.8.26;

import { Test, console } from "forge-std/Test.sol";
import { KittyCoin } from "src/KittyCoin.sol";
import { KittyPool } from "src/KittyPool.sol";
import { KittyVault, IAavePool } from "src/KittyVault.sol";
import { DeployKittyFi, HelperConfig } from "script/DeployKittyFi.s.sol";
import { ERC20Mock } from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";
import { MockV3Aggregator } from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "./Utils/Cheats.sol";

contract KittyFiInv {
    KittyCoin kittyCoin;
    KittyPool kittyPool;
    KittyVault wethVault;
    address meowntainer; 
    
    uint256 AMOUNT = 10e18;
    StdCheats cheats = StdCheats(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    address aavePool = 0x6Ae43d3271ff6888e7Fc43Fd7321a503ff738951;
    address euroPriceFeed = 0x1a81afB8146aeFfCFc5E50e8479e826E7D55b910;
    address ethUsdPriceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    address btcUsdPriceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
    address usdcUsdPriceFeed = 0xA2F78ab2355fe2f984D808B5CeE7FD0A93D5270E;
    address weth = 0xC558DBdd856501FCd9aaF1E62eae57A9F0629a3c;
    address wbtc = 0x29f2D40B0605204364af54EC677bD022dA425d03;
    address usdc = 0x94a9D9AC8a22534E3FaCa9F4e7F2E2cf85d5E4C8;

    constructor() {
        meowntainer = msg.sender; // Set the meowntainer to the contract deployer

        kittyPool = new KittyPool(meowntainer, euroPriceFeed, aavePool);

        cheats.prank(meowntainer);
        kittyPool.meownufactureKittyVault(weth, ethUsdPriceFeed);

        kittyCoin = KittyCoin(kittyPool.getKittyCoin());
        wethVault = KittyVault(kittyPool.getTokenToVault(weth));
    }

    function test_constructorState() public {
        assert(kittyPool.getMeowntainer() == meowntainer);
        assert(kittyPool.getKittyCoin() == address(kittyCoin));
        assert(kittyPool.getTokenToVault(weth) == address(wethVault));
    }

    function testFuzz_Deposit(uint96 rawAmount) public {
        uint256 amount = bound(uint256(rawAmount), 1e9, AMOUNT); // avoid dust/zero
        address user = address(uint160(uint256(keccak256(abi.encode(rawAmount, "USER")))));

        cheats.deal(user, amount);

        uint256 prev = wethVault.totalMeowllateralInVault();
        cheats.startPrank(user);
        IERC20(weth).approve(address(wethVault), amount);
        kittyPool.depawsitMeowllateral(weth, amount);
        cheats.stopPrank();

        assert(wethVault.totalMeowllateralInVault() == prev + amount);
        assert(IERC20(weth).balanceOf(address(wethVault)) == prev + amount);
    }

    function testFuzz_MultiUserAccumulation(uint96 a, uint96 b) public {
        uint256 amtA = bound(uint256(a), 0, AMOUNT);
        uint256 amtB = bound(uint256(b), 0, AMOUNT);
        address userA = address(0xAAA1);
        address userB = address(0xBBB2);

        cheats.deal(userA, amtA);
        cheats.deal(userB, amtB);

        uint256 prev = wethVault.totalMeowllateralInVault();

        cheats.startPrank(userA);
        if (amtA > 0) {
            IERC20(weth).approve(address(wethVault), amtA);
            kittyPool.depawsitMeowllateral(weth, amtA);
        }
        cheats.stopPrank();

        cheats.startPrank(userB);
        if (amtB > 0) {
            IERC20(weth).approve(address(wethVault), amtB);
            kittyPool.depawsitMeowllateral(weth, amtB);
        }
        cheats.stopPrank();

        assert(
            wethVault.totalMeowllateralInVault() == prev + amtA + amtB);
    }

    function testFuzz_MintCollateral(uint96 rawAmount) public {
        uint256 amount = bound(uint256(rawAmount), 1e9, AMOUNT);
        address user = msg.sender;

        uint256 prevBalance = IERC20(weth).balanceOf(user);

        cheats.deal(user, amount);
        cheats.startPrank(user);
        kittyPool.meowintKittyCoin(amount);
        cheats.stopPrank();

        assert(IERC20(weth).balanceOf(user) == amount + prevBalance);
    }

    function testFuzz_MintRespectCollateral(uint96 depositRaw, uint96 mintRaw) public {
        uint256 deposit = bound(uint256(depositRaw), 1e9, AMOUNT);
        uint256 mintAmount = uint256(mintRaw);
        address user1 = address(0xBEEF);
        address user2 = address(0xC0FFEE);

        KittyPool _kittyPool = new KittyPool(user1, euroPriceFeed, aavePool);

        cheats.prank(user1);
        _kittyPool.meownufactureKittyVault(weth, ethUsdPriceFeed);
        cheats.stopPrank();

        kittyCoin = KittyCoin(_kittyPool.getKittyCoin());
        wethVault = KittyVault(_kittyPool.getTokenToVault(weth));

        cheats.deal(user2, deposit);
        cheats.startPrank(user2);
        IERC20(weth).approve(address(wethVault), deposit);
        _kittyPool.depawsitMeowllateral(weth, deposit);
        _kittyPool.meowintKittyCoin(mintAmount);
        cheats.stopPrank();

        assert(kittyCoin.balanceOf(user2) == mintAmount);
    }



    function bound (uint256 value, uint256 min, uint256 max) internal pure returns (uint256) {
        require(min <= max, "Invalid bounds");
        if (value < min) return min;
        if (value > max) return max;
        return value;
    }
}