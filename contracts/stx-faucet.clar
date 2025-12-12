;; STX Faucet Contract
;; Allows a sponsored transaction to request 1 STX in exchange
;; for a defined amount of sBTC tokens.
;; The ratio can be updated with 1 hour notice by the contract deployer.
;; Sponsor must be the contract deployer.


(define-constant faucet-provider tx-sender)
(define-constant one-stx u1000000)
(define-constant one-hour u3600)
(define-constant err-unauthorized (err u401))
(define-constant err-no-sponsor (err u500))

(define-map sbtc-to-stx-ratios
  uint
  uint
)
(define-data-var update-time uint stacks-block-time)
(define-data-var next-update-time uint u0)

(map-set sbtc-to-stx-ratios stacks-block-time u320)

(define-public (request-one-stx)
  (let (
      (sponsor (unwrap! tx-sponsor? err-no-sponsor))
      (ratio (get-sbtc-to-stx-ratio))
    )
    (asserts! (is-eq sponsor faucet-provider) err-unauthorized)

    ;; send sbtc to faucet
    (try! (contract-call? 'SM3VDXK3WZZSA84XXFKAFAF15NNZX32CTSG82JFQ4.sbtc-token
      transfer ratio tx-sender sponsor none
    ))
    ;; send stx from faucet
    (as-contract? ((with-stx one-stx))
      (try! (stx-transfer? one-stx current-contract tx-sender))
    )
  )
)

(define-private (get-sbtc-to-stx-ratio)
  (let ((next-update (var-get next-update-time)))
    ;; update update-time if next-update reached
    (and
      (>= stacks-block-time next-update)
      (var-set update-time next-update)
    )
    (unwrap-panic (map-get? sbtc-to-stx-ratios (var-get update-time)))
  )
)

(define-read-only (get-ratio)
  {
    last-update: (var-get update-time),
    current-ratio: (map-get? sbtc-to-stx-ratios (var-get update-time)),
    next-update: (var-get next-update-time),
    next-ratio: (map-get? sbtc-to-stx-ratios (var-get next-update-time)),
  }
)

(define-public (admin-update-sbtc-to-stx-ratio (new-ratio uint))
  (let ((next-update (+ stacks-block-time one-hour)))
    ;; 1 hours
    (asserts! (is-eq tx-sender faucet-provider) err-unauthorized)
    (map-set sbtc-to-stx-ratios next-update new-ratio)
    (var-set next-update-time next-update)
    (print {
      new-ratio: new-ratio,
      next-update-time: next-update,
    })
    (ok new-ratio)
  )
)

(define-public (admin-sweep-faucet)
  (let ((balance (stx-get-balance current-contract)))
    (asserts! (is-eq tx-sender faucet-provider) err-unauthorized)
    (as-contract? ((with-stx balance))
      (try! (stx-transfer? balance current-contract faucet-provider))
    )
  )
)
