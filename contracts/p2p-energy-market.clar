;; title: p2p-energy-market
;; summary: Simple local order book for kWh trades in a time-slot market.

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_ORDER_UNKNOWN u101)
(define-constant ERR_ORDER_CLOSED u102)
(define-constant ERR_BAD_SIDE u103)

(define-constant SIDE_BUY u0)
(define-constant SIDE_SELL u1)

(define-data-var next-order-id uint u1)
(define-data-var next-trade-id uint u1)

(define-map orders
  { id: uint }
  { trader: principal,
    side: uint,
    time-slot: uint,
    price: uint,
    quantity-kwh: uint,
    filled-kwh: uint,
    open: bool })

(define-map trades
  { id: uint }
  { buy-order-id: uint,
    sell-order-id: uint,
    time-slot: uint,
    price: uint,
    quantity-kwh: uint })

(define-private (is-sender (who principal))
  (is-eq tx-sender who))

(define-private (validate-side (side uint))
  (if (or (is-eq side SIDE_BUY) (is-eq side SIDE_SELL))
      (ok true)
      (err ERR_BAD_SIDE)))

(define-public (place-order
    (side uint)
    (time-slot uint)
    (price uint)
    (quantity-kwh uint))
  (begin
    (try! (validate-side side))
    (let ((oid (var-get next-order-id)))
      (begin
        (map-set orders
          { id: oid }
          { trader: tx-sender,
            side: side,
            time-slot: time-slot,
            price: price,
            quantity-kwh: quantity-kwh,
            filled-kwh: u0,
            open: true })
        (var-set next-order-id (+ oid u1))
        (ok oid)))))

(define-public (cancel-order (order-id uint))
  (match (map-get? orders { id: order-id })
    order
    (if (not (is-sender (get trader order)))
        (err ERR_UNAUTHORIZED)
        (if (get open order)
            (begin
              (map-set orders
                { id: order-id }
                { trader: (get trader order),
                  side: (get side order),
                  time-slot: (get time-slot order),
                  price: (get price order),
                  quantity-kwh: (get quantity-kwh order),
                  filled-kwh: (get filled-kwh order),
                  open: false })
              (ok true))
            (err ERR_ORDER_CLOSED)))
    (err ERR_ORDER_UNKNOWN)))

(define-public (match-order
    (taker-side uint)
    (resting-order-id uint)
    (time-slot uint)
    (price uint)
    (quantity-kwh uint))
  (begin
    (try! (validate-side taker-side))
    (match (map-get? orders { id: resting-order-id })
      resting
      (if (or (not (get open resting))
              (not (is-eq (get time-slot resting) time-slot)))
          (err ERR_ORDER_CLOSED)
          (let
            ((rest-side (get side resting)))
            (if (is-eq rest-side taker-side)
                (err ERR_BAD_SIDE)
                (let
                  ((rest-remaining (- (get quantity-kwh resting)
                                       (get filled-kwh resting)))
                   (trade-qty (if (> quantity-kwh rest-remaining)
                                  rest-remaining
                                  quantity-kwh))
                   (tid (var-get next-trade-id))
                   (new-filled (+ (get filled-kwh resting) trade-qty))
                   (still-open (< new-filled (get quantity-kwh resting)))
                   (buy-id (if (is-eq taker-side SIDE_BUY)
                               resting-order-id
                               resting-order-id))
                   (sell-id (if (is-eq taker-side SIDE_BUY)
                                resting-order-id
                                resting-order-id)))
                  (begin
                    (map-set orders
                      { id: resting-order-id }
                      { trader: (get trader resting),
                        side: rest-side,
                        time-slot: (get time-slot resting),
                        price: (get price resting),
                        quantity-kwh: (get quantity-kwh resting),
                        filled-kwh: new-filled,
                        open: still-open })
                    (map-set trades
                      { id: tid }
                      { buy-order-id: buy-id,
                        sell-order-id: sell-id,
                        time-slot: time-slot,
                        price: price,
                        quantity-kwh: trade-qty })
                    (var-set next-trade-id (+ tid u1))
                    (ok tid))))))
      (err ERR_ORDER_UNKNOWN))))

(define-read-only (get-order (order-id uint))
  (map-get? orders { id: order-id }))

(define-read-only (get-trade (trade-id uint))
  (map-get? trades { id: trade-id }))

