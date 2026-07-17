// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

/**
 * @title ABIEncoderDemo
 * @author Manu MA
 * @dev contract for different uses of abi.encodePacked in Defi protocols
 */
contract ABIEncoderDemo {
    // Event to show codification
    event DataEncoded(bytes32 indexed hash, bytes encodedData);
    event PoolIdentifierCreated(bytes32 indexed poolId, address token, uint256 rate);
    event UserPositionEncoder(bytes32 indexed positionId, address user, uint256 amount);

    // Functions

    /**
     * @dev function encode pools parametres
     * @param tokenA first pool token
     * @param tokenB second pool token
     * @param fee pool fee
     * @return poolId pool id identifier (unique)
     */
    function createPoolId(address tokenA, address tokenB, uint24 fee) external pure returns (bytes32 poolId) {
        // Import: order of tokens
        // Order tokens from largest to smallest
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);

        // Use of ABI.ENCODEPACKED: Create unique pool id
        poolId = keccak256(abi.encodePacked(token0, token1, fee));
    }

    /**
     * @dev Encodes data for a trading position
     * @param user user who execute pool
     * @param tokenIn addres token entry
     * @param tokenOut address token output
     * @param amountIn amount that user send to trading
     * @param minAmountOut minimun amount that user want recieve
     * @return positionId position id
     * @return encodeData all data encode
     */
    function encodeTradingPosition(address user, address tokenIn, address tokenOut, uint256 amountIn, uint256 minAmountOut)
        external
        view
        returns (bytes32 positionId, bytes memory encodeData)
    {
        // EncodeData that return
        encodeData = abi.encodePacked(user, tokenIn, tokenOut, amountIn, minAmountOut, block.timestamp);

        // Create unique identifier for position
        positionId = keccak256(encodeData);
    }
}
