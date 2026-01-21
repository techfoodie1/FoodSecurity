;; FoodSecurity - Agricultural Development Grants Platform
;; Tracks grants and yield improvements for farmers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-grant-not-active (err u105))

;; Data Variables
(define-data-var grant-id-nonce uint u0)

;; Data Maps
(define-map grants
  { grant-id: uint }
  {
    farmer: principal,
    amount: uint,
    crop-type: (string-ascii 50),
    land-size: uint,
    baseline-yield: uint,
    target-yield: uint,
    current-yield: uint,
    active: bool,
    granted-at: uint
  }
)

(define-map farmer-grants
  { farmer: principal }
  { grant-ids: (list 20 uint) }
)

(define-map yield-records
  { grant-id: uint, record-id: uint }
  {
    yield-amount: uint,
    recorded-at: uint,
    notes: (string-ascii 200)
  }
)

(define-map grant-record-count
  { grant-id: uint }
  { count: uint }
)

;; Read-only functions
(define-read-only (get-grant (grant-id uint))
  (map-get? grants { grant-id: grant-id })
)

(define-read-only (get-farmer-grants (farmer principal))
  (default-to { grant-ids: (list) }
    (map-get? farmer-grants { farmer: farmer }))
)

(define-read-only (get-yield-record (grant-id uint) (record-id uint))
  (map-get? yield-records { grant-id: grant-id, record-id: record-id })
)

(define-read-only (get-record-count (grant-id uint))
  (default-to { count: u0 }
    (map-get? grant-record-count { grant-id: grant-id }))
)

(define-read-only (calculate-improvement (grant-id uint))
  (match (map-get? grants { grant-id: grant-id })
    grant-data
      (let
        (
          (baseline (get baseline-yield grant-data))
          (current (get current-yield grant-data))
        )
        (if (> baseline u0)
          (ok (/ (* (- current baseline) u100) baseline))
          (ok u0)
        )
      )
    err-not-found
  )
)

;; Public functions
(define-public (create-grant 
  (farmer principal)
  (amount uint)
  (crop-type (string-ascii 50))
  (land-size uint)
  (baseline-yield uint)
  (target-yield uint))
  (let
    (
      (new-grant-id (+ (var-get grant-id-nonce) u1))
      (current-grants (get grant-ids (get-farmer-grants farmer)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set grants
      { grant-id: new-grant-id }
      {
        farmer: farmer,
        amount: amount,
        crop-type: crop-type,
        land-size: land-size,
        baseline-yield: baseline-yield,
        target-yield: target-yield,
        current-yield: baseline-yield,
        active: true,
        granted-at: burn-block-height
      }
    )
    
    (map-set farmer-grants
      { farmer: farmer }
      { grant-ids: (unwrap-panic (as-max-len? (append current-grants new-grant-id) u20)) }
    )
    
    (map-set grant-record-count
      { grant-id: new-grant-id }
      { count: u0 }
    )
    
    (var-set grant-id-nonce new-grant-id)
    (ok new-grant-id)
  )
)

(define-public (record-yield 
  (grant-id uint)
  (yield-amount uint)
  (notes (string-ascii 200)))
  (let
    (
      (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
      (farmer (get farmer grant))
      (record-count-data (get-record-count grant-id))
      (new-record-id (+ (get count record-count-data) u1))
    )
    (asserts! (is-eq tx-sender farmer) err-unauthorized)
    (asserts! (get active grant) err-grant-not-active)
    
    (map-set yield-records
      { grant-id: grant-id, record-id: new-record-id }
      {
        yield-amount: yield-amount,
        recorded-at: burn-block-height,
        notes: notes
      }
    )
    
    (map-set grants
      { grant-id: grant-id }
      (merge grant { current-yield: yield-amount })
    )
    
    (map-set grant-record-count
      { grant-id: grant-id }
      { count: new-record-id }
    )
    
    (ok new-record-id)
  )
)

(define-public (deactivate-grant (grant-id uint))
  (let
    (
      (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set grants
      { grant-id: grant-id }
      (merge grant { active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-grant (grant-id uint))
  (let
    (
      (grant (unwrap! (map-get? grants { grant-id: grant-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set grants
      { grant-id: grant-id }
      (merge grant { active: true })
    )
    (ok true)
  )
)