;; title: TidalTrade
;; version: 1.0.0
;; summary: Marine economy synthetic protocol for blue sector asset tokenization
;; description: Tracks fisheries, shipping logistics, and blue sector innovation through on-chain asset tokenization

;; traits
;;

;; token definitions
;; SIP-010 compliant fungible token for TidalTrade governance and utility
(define-fungible-token tidal-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-asset-inactive (err u106))
(define-constant err-invalid-sector (err u107))

;; Asset type constants
(define-constant SECTOR-FISHERIES u1)
(define-constant SECTOR-SHIPPING u2)
(define-constant SECTOR-INNOVATION u3)

;; Asset status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-INACTIVE u2)
(define-constant STATUS-RETIRED u3)

;; data vars
;;
(define-data-var asset-id-nonce uint u0)
(define-data-var total-value-locked uint u0)
(define-data-var protocol-enabled bool true)

;; data maps
;;

;; Marine asset registry
(define-map marine-assets
  { asset-id: uint }
  {
    owner: principal,
    sector: uint,
    name: (string-ascii 50),
    token-supply: uint,
    value-per-token: uint,
    status: uint,
    created-at: uint,
    metadata-uri: (optional (string-ascii 256))
  }
)

;; Asset ownership tracking
(define-map asset-balances
  { asset-id: uint, holder: principal }
  { balance: uint }
)

;; Operator permissions for asset management
(define-map asset-operators
  { asset-id: uint, operator: principal }
  { authorized: bool }
)

;; Sector statistics
(define-map sector-stats
  { sector: uint }
  {
    total-assets: uint,
    total-value: uint,
    active-assets: uint
  }
)

;; User portfolio tracking
(define-map user-portfolios
  { user: principal }
  {
    total-assets: uint,
    total-value: uint,
    last-activity: uint
  }
)

;; public functions
;;

;; Initialize or update sector statistics
(define-public (initialize-sector (sector uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-sector sector) err-invalid-sector)
    (ok (map-set sector-stats
      { sector: sector }
      {
        total-assets: u0,
        total-value: u0,
        active-assets: u0
      }
    ))
  )
)

;; Register a new marine economy asset
(define-public (register-asset
  (sector uint)
  (name (string-ascii 50))
  (token-supply uint)
  (value-per-token uint)
  (metadata-uri (optional (string-ascii 256)))
)
  (let
    (
      (new-asset-id (+ (var-get asset-id-nonce) u1))
      (total-value (* token-supply value-per-token))
    )
    (asserts! (var-get protocol-enabled) err-unauthorized)
    (asserts! (is-valid-sector sector) err-invalid-sector)
    (asserts! (> token-supply u0) err-invalid-amount)
    (asserts! (> value-per-token u0) err-invalid-amount)

    ;; Create the asset
    (map-set marine-assets
      { asset-id: new-asset-id }
      {
        owner: tx-sender,
        sector: sector,
        name: name,
        token-supply: token-supply,
        value-per-token: value-per-token,
        status: STATUS-ACTIVE,
        created-at: stacks-block-height,
        metadata-uri: metadata-uri
      }
    )

    ;; Assign initial balance to creator
    (map-set asset-balances
      { asset-id: new-asset-id, holder: tx-sender }
      { balance: token-supply }
    )

    ;; Update sector statistics
    (update-sector-stats sector total-value true)

    ;; Update user portfolio
    (update-user-portfolio tx-sender total-value true)

    ;; Increment nonce
    (var-set asset-id-nonce new-asset-id)

    ;; Update total value locked
    (var-set total-value-locked (+ (var-get total-value-locked) total-value))

    (ok new-asset-id)
  )
)

;; Transfer asset tokens between users
(define-public (transfer-asset-tokens
  (asset-id uint)
  (amount uint)
  (recipient principal)
)
  (let
    (
      (sender-balance (get-asset-balance asset-id tx-sender))
      (recipient-balance (get-asset-balance asset-id recipient))
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (is-eq (get status asset-info) STATUS-ACTIVE) err-asset-inactive)
    (asserts! (>= sender-balance amount) err-insufficient-balance)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Update sender balance
    (map-set asset-balances
      { asset-id: asset-id, holder: tx-sender }
      { balance: (- sender-balance amount) }
    )

    ;; Update recipient balance
    (map-set asset-balances
      { asset-id: asset-id, holder: recipient }
      { balance: (+ recipient-balance amount) }
    )

    ;; Update portfolios
    (let ((token-value (* amount (get value-per-token asset-info))))
      (update-user-portfolio tx-sender token-value false)
      (update-user-portfolio recipient token-value true)
    )

    (ok true)
  )
)

;; Update asset value per token (only owner or authorized operator)
(define-public (update-asset-value
  (asset-id uint)
  (new-value-per-token uint)
)
  (let
    (
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-not-found))
      (is-owner (is-eq tx-sender (get owner asset-info)))
      (is-operator (default-to false (get authorized (map-get? asset-operators { asset-id: asset-id, operator: tx-sender }))))
    )
    (asserts! (or is-owner is-operator) err-unauthorized)
    (asserts! (> new-value-per-token u0) err-invalid-amount)

    (ok (map-set marine-assets
      { asset-id: asset-id }
      (merge asset-info { value-per-token: new-value-per-token })
    ))
  )
)

;; Authorize an operator for asset management
(define-public (authorize-operator
  (asset-id uint)
  (operator principal)
)
  (let
    (
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset-info)) err-unauthorized)

    (ok (map-set asset-operators
      { asset-id: asset-id, operator: operator }
      { authorized: true }
    ))
  )
)

;; Revoke operator authorization
(define-public (revoke-operator
  (asset-id uint)
  (operator principal)
)
  (let
    (
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner asset-info)) err-unauthorized)

    (ok (map-set asset-operators
      { asset-id: asset-id, operator: operator }
      { authorized: false }
    ))
  )
)

;; Update asset status
(define-public (update-asset-status
  (asset-id uint)
  (new-status uint)
)
  (let
    (
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) err-not-found))
      (is-owner (is-eq tx-sender (get owner asset-info)))
      (is-operator (default-to false (get authorized (map-get? asset-operators { asset-id: asset-id, operator: tx-sender }))))
    )
    (asserts! (or is-owner is-operator) err-unauthorized)

    (ok (map-set marine-assets
      { asset-id: asset-id }
      (merge asset-info { status: new-status })
    ))
  )
)

;; Mint TidalTrade governance tokens (owner only)
(define-public (mint-tidal-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (ft-mint? tidal-token amount recipient)
  )
)

;; Transfer TidalTrade tokens
(define-public (transfer-tidal-tokens (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (ft-transfer? tidal-token amount sender recipient)
  )
)

;; Protocol admin: enable/disable protocol
(define-public (set-protocol-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set protocol-enabled enabled))
  )
)

;; read only functions
;;

;; Get asset information
(define-read-only (get-asset-info (asset-id uint))
  (map-get? marine-assets { asset-id: asset-id })
)

;; Get asset balance for a holder
(define-read-only (get-asset-balance (asset-id uint) (holder principal))
  (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, holder: holder })))
)

;; Get total asset value for a holder
(define-read-only (get-asset-total-value (asset-id uint) (holder principal))
  (let
    (
      (balance (get-asset-balance asset-id holder))
      (asset-info (unwrap! (map-get? marine-assets { asset-id: asset-id }) (err u0)))
    )
    (ok (* balance (get value-per-token asset-info)))
  )
)

;; Check if an operator is authorized
(define-read-only (is-authorized-operator (asset-id uint) (operator principal))
  (default-to false (get authorized (map-get? asset-operators { asset-id: asset-id, operator: operator })))
)

;; Get sector statistics
(define-read-only (get-sector-stats (sector uint))
  (map-get? sector-stats { sector: sector })
)

;; Get user portfolio
(define-read-only (get-user-portfolio (user principal))
  (map-get? user-portfolios { user: user })
)

;; Get current asset ID nonce
(define-read-only (get-asset-nonce)
  (ok (var-get asset-id-nonce))
)

;; Get total value locked in protocol
(define-read-only (get-total-value-locked)
  (ok (var-get total-value-locked))
)

;; Get protocol enabled status
(define-read-only (is-protocol-enabled)
  (ok (var-get protocol-enabled))
)

;; Get TidalTrade token balance
(define-read-only (get-tidal-balance (account principal))
  (ok (ft-get-balance tidal-token account))
)

;; Get TidalTrade token supply
(define-read-only (get-tidal-supply)
  (ok (ft-get-supply tidal-token))
)

;; private functions
;;

;; Validate sector type
(define-private (is-valid-sector (sector uint))
  (or
    (is-eq sector SECTOR-FISHERIES)
    (or (is-eq sector SECTOR-SHIPPING) (is-eq sector SECTOR-INNOVATION))
  )
)

;; Update sector statistics
(define-private (update-sector-stats (sector uint) (value uint) (increment bool))
  (let
    (
      (current-stats (default-to
        { total-assets: u0, total-value: u0, active-assets: u0 }
        (map-get? sector-stats { sector: sector })
      ))
    )
    (map-set sector-stats
      { sector: sector }
      {
        total-assets: (if increment
          (+ (get total-assets current-stats) u1)
          (get total-assets current-stats)
        ),
        total-value: (if increment
          (+ (get total-value current-stats) value)
          (- (get total-value current-stats) value)
        ),
        active-assets: (if increment
          (+ (get active-assets current-stats) u1)
          (get active-assets current-stats)
        )
      }
    )
  )
)

;; Update user portfolio
(define-private (update-user-portfolio (user principal) (value uint) (increment bool))
  (let
    (
      (current-portfolio (default-to
        { total-assets: u0, total-value: u0, last-activity: u0 }
        (map-get? user-portfolios { user: user })
      ))
    )
    (map-set user-portfolios
      { user: user }
      {
        total-assets: (if increment
          (+ (get total-assets current-portfolio) u1)
          (get total-assets current-portfolio)
        ),
        total-value: (if increment
          (+ (get total-value current-portfolio) value)
          (if (>= (get total-value current-portfolio) value)
            (- (get total-value current-portfolio) value)
            u0
          )
        ),
        last-activity: stacks-block-height
      }
    )
  )
)
