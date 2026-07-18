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

    // Errors
    error ArraysLengthNotEquals();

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
    function encodeTradingPosition(
        address user,
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minAmountOut
    ) external view returns (bytes32 positionId, bytes memory encodeData) {
        // EncodeData that return
        encodeData = abi.encodePacked(user, tokenIn, tokenOut, amountIn, minAmountOut, block.timestamp);

        // Create unique identifier for position
        positionId = keccak256(encodeData);
    }

    /**
     * @dev Encodes data for swap on Dex
     * @param path Array tokens for the swap
     * @param amount Array amount of token path
     * @param deadline Transaction deadline
     * @return swapData encode SwapData
     */
    function encodeSwapData(address[] calldata path, address[] calldata amount, uint256 deadline)
        external
        pure
        returns (bytes memory swapData)
    {
        require(path.length == amount.length, ArraysLengthNotEquals());

        // Encode path
        bytes memory pathData;
        for (uint256 i = 0; i < path.length; i++) {
            pathData = abi.encodePacked(pathData, path[i]);
        }

        // Encode amount
        bytes memory amountData;
        for (uint256 i = 0; i < amount.length; i++) {
            amountData = abi.encodePacked(amountData, amount[i]);
        }

        // Combine everythings
        swapData = abi.encodePacked(amountData, pathData);
    }

    /**
     * @dev Encodes data for a limit order
     * @param maker Maker address
     * @param taker Taker address
     * @param tokenIn Input token
     * @param tokenOut Output token
     * @param amountIn Input amount
     * @param amountOut Output amount
     * @param nonce Unique nonce
     * @return orderHash Order hash
     * @return orderData Order data encoded order data
     */
    function encodeLimitOrder(
        address maker,
        address taker,
        address tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 amountOut,
        uint256 nonce
    ) external pure returns (bytes32 orderHash, bytes memory orderData) {
        // EncodeData that return, also it is posible add a unique string for differentiate type of operation
        // nonce => It functions as a counter....1,2,3,4,etc
        orderData = abi.encodePacked(maker, taker, tokenIn, tokenOut, amountIn, amountOut, nonce, "LIMIT_ORDER_V1");

        // Create unique identifier
        orderHash = keccak256(orderData);
    }

    /**
     * @dev Encodes data for yield farming position
     * @param user User address
     * @param poolId Pool identifier
     * @param amount Staked amount
     * @param startTime Start time of position
     * @return positionId Position identifier
     */
    function encodeYieldPosition(address user, bytes32 poolId, uint256 amount, uint256 startTime)
        external
        pure
        returns (bytes32 positionId)
    {
        // Create unique identifier
        positionId = keccak256(abi.encodePacked(user, poolId, amount, startTime, "YIELD_POSITION"));
    }

    /**
     * @dev Encodes data for flash loan
     * @param token Flash loan token
     * @param amount Loan amount
     * @param callbackData callback data
     * @return flashData Encode flash loan data
     */
    function encodeFlashLoanData(address token, uint256 amount, bytes calldata callbackData)
        external
        pure
        returns (bytes32 flashData)
    {
        // Create unique identifier
        flashData = keccak256(abi.encodePacked(token, amount, amount, callbackData, "FLASH_LOAN_V1"));
    }

    /**
     * @dev Encodes configuration staking pool
     * @param token token address
     * @param rewardRate reward rate
     * @param lockPeriod time lock your tokens
     * @param maxStakers maximum number of staker
     * @return poolConfig Encode configuration data
     */
    function encodeStakingPoolConfig(address token, uint256 rewardRate, uint256 lockPeriod, uint256 maxStakers)
        external
        view
        returns (bytes memory poolConfig)
    {
        // Create unique identifier
        poolConfig = abi.encodePacked(token, rewardRate, lockPeriod, maxStakers, block.timestamp);
    }

    /**
     * @dev Creates unique hash for a user across multiple pools
     * @param user token address
     * @param poolsId reward rate
     * @return userHash Unique user hash
     */
    function encodeUserMultiPoolHash(address user, bytes32[] calldata poolsId)
        external
        pure
        returns (bytes32 userHash)
    {
        bytes memory data = abi.encodePacked(user);

        for (uint256 i = 0; i < poolsId.length; i++) {
            data = abi.encodePacked(data, poolsId[i]);
        }
        // Create unique identifier
        data = abi.encodePacked(data, "MULTI_POOL_USER");
        userHash = keccak256(data);
    }


    /**
     * @dev Encodes data for a yield farming strategy
     * @param strategyName Name of the strategy
     * @param pools Array of involved pools
     * @param weights Array of weights for each pool
     * @return strategyData Encoded strategy data
     */
    function encodeYieldStrategy(
        string calldata strategyName,
        address[] calldata pools,
        uint256[] calldata weights
    ) external pure returns (bytes memory strategyData) {
        require(pools.length == weights.length, "Arrays length mismatch");
        
        // Encode strategy name
        bytes memory nameData = abi.encodePacked(strategyName);
        
        // Encode pools
        bytes memory poolsData;
        for (uint i = 0; i < pools.length; i++) {
            poolsData = abi.encodePacked(poolsData, pools[i]);
        }
        
        // Encode weights
        bytes memory weightsData;
        for (uint i = 0; i < weights.length; i++) {
            weightsData = abi.encodePacked(weightsData, weights[i]);
        }
        
        // Combine everything
        strategyData = abi.encodePacked(
            nameData,
            poolsData,
            weightsData,
            "YIELD_STRATEGY_V1"
        );
    }
    
    /**
     * @dev Demonstrates encoding data for a cross-chain bridge
     * @param sourceChain Source chain
     * @param targetChain Target chain
     * @param token Token to transfer
     * @param amount Amount
     * @param recipient Recipient
     * @return bridgeData Encoded bridge data
     */
    function encodeCrossChainBridgeData(
        uint256 sourceChain,
        uint256 targetChain,
        address token,
        uint256 amount,
        address recipient
    ) external pure returns (bytes memory bridgeData) {
        bridgeData = abi.encodePacked(
            sourceChain,
            targetChain,
            token,
            amount,
            recipient,
            "CROSS_CHAIN_BRIDGE"
        );
    }
    
    /**
     * @dev Creates a unique identifier for a DeFi transaction
     * @param txType Transaction type
     * @param user User
     * @param timestamp Timestamp
     * @param nonce Unique nonce
     * @return txId Unique transaction identifier
     */
    function createDeFiTransactionId(
        string calldata txType,
        address user,
        uint256 timestamp,
        uint256 nonce
    ) external pure returns (bytes32 txId) {
        txId = keccak256(
            abi.encodePacked(
                txType,
                user,
                timestamp,
                nonce,
                "DEFI_TX"
            )
        );
    }
    
    /**
     * @dev Encodes data for a stop loss order
     * @param user User address
     * @param token Token to sell
     * @param amount Amount to sell
     * @param stopPrice Stop loss price
     * @param triggerPrice Trigger price
     * @return stopLossData Encoded order data
     */
    function encodeStopLossOrder(
        address user,
        address token,
        uint256 amount,
        uint256 stopPrice,
        uint256 triggerPrice
    ) external pure returns (bytes memory stopLossData) {
        stopLossData = abi.encodePacked(
            user,
            token,
            amount,
            stopPrice,
            triggerPrice,
            "STOP_LOSS_ORDER"
        );
    }
    
    /**
     * @dev Encodes data for a take profit order
     * @param user User address
     * @param token Token to sell
     * @param amount Amount to sell
     * @param takeProfitPrice Take profit price
     * @return takeProfitData Encoded order data
     */
    function encodeTakeProfitOrder(
        address user,
        address token,
        uint256 amount,
        uint256 takeProfitPrice
    ) external pure returns (bytes memory takeProfitData) {
        takeProfitData = abi.encodePacked(
            user,
            token,
            amount,
            takeProfitPrice,
            "TAKE_PROFIT_ORDER"
        );
    }
    
    /**
     * @dev Encodes data for a trailing stop order
     * @param user User address
     * @param token Token to sell
     * @param amount Amount to sell
     * @param trailingPercent Trailing percentage
     * @param activationPrice Activation price
     * @return trailingStopData Encoded order data
     */
    function encodeTrailingStopOrder(
        address user,
        address token,
        uint256 amount,
        uint256 trailingPercent,
        uint256 activationPrice
    ) external pure returns (bytes memory trailingStopData) {
        trailingStopData = abi.encodePacked(
            user,
            token,
            amount,
            trailingPercent,
            activationPrice,
            "TRAILING_STOP_ORDER"
        );
    }


}
