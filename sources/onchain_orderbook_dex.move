// For Move coding conventions, see
// https://docs.sui.io/concepts/sui-move-concepts/conventions


module onchain_orderbook_dex::onchain_orderbook_dex {

    /// Order resource stored on-chain
    public struct Order has store,drop {
        owner: address,
        side: u8,          // 0 = Buy, 1 = Sell
        price: u64,
        amount: u64,
    }

    /// The orderbook object (shared across everyone)
    public struct Orderbook has key {
        id: UID,
        buy_orders: vector<Order>,
        sell_orders: vector<Order>,
    }

    /// Initialize the orderbook (only once)
    fun init(ctx: &mut TxContext) {
        let orderbook = Orderbook {
            id: object::new(ctx),
            buy_orders: vector::empty<Order>(),
            sell_orders: vector::empty<Order>(),
        };
        transfer::share_object(orderbook);
    }

    /// Place a new order
    public fun place_order(
        orderbook: &mut Orderbook,
        side: u8,
        price: u64,
        amount: u64,
        ctx: &mut TxContext
    ) {
        let order = Order {
            owner: tx_context::sender(ctx),
            side,
            price,
            amount,
        };

        if (side == 0) {
            vector::push_back(&mut orderbook.buy_orders, order);
        } else {
            vector::push_back(&mut orderbook.sell_orders, order);
        };
    }

    /// Cancel an order (by index for now)
    public fun cancel_order(
        orderbook: &mut Orderbook,
        side: u8,
        index: u64
    ) {
        if (side == 0) {
            vector::remove(&mut orderbook.buy_orders, index);
        } else {
            vector::remove(&mut orderbook.sell_orders, index);
        };
    }
}

