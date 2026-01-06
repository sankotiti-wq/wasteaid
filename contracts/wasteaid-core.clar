;; WasteAid - Blockchain Food Waste Redistribution Platform
;; A decentralized system connecting food donors with recipients to reduce waste and combat hunger

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-quantity (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-not-available (err u107))
(define-constant err-invalid-input (err u108))
(define-constant err-insufficient-capacity (err u109))

;; Donation status codes
(define-constant status-available u1)
(define-constant status-claimed u2)
(define-constant status-completed u3)
(define-constant status-cancelled u4)

;; Food categories
(define-constant category-produce u1)
(define-constant category-dairy u2)
(define-constant category-bakery u3)
(define-constant category-prepared-meals u4)
(define-constant category-packaged-goods u5)
(define-constant category-other u6)

;; Data Variables
(define-data-var donation-counter uint u0)
(define-data-var match-counter uint u0)
(define-data-var total-food-redistributed uint u0)

;; Data Maps

;; Donor registry
(define-map donors
  principal
  {
    business-name: (string-ascii 100),
    contact-info: (string-ascii 100),
    location: (string-ascii 100),
    total-donations: uint,
    reputation-score: uint,
    is-active: bool,
    registered-at: uint
  }
)

;; Recipient registry
(define-map recipients
  principal
  {
    organization-name: (string-ascii 100),
    recipient-type: (string-ascii 50),
    capacity: uint,
    total-received: uint,
    reputation-score: uint,
    is-verified: bool,
    registered-at: uint
  }
)

;; Donation listings
(define-map donations
  uint
  {
    donor: principal,
    food-category: uint,
    quantity: uint,
    description: (string-ascii 200),
    expiration-block: uint,
    status: uint,
    listed-at: uint,
    location-details: (string-ascii 100)
  }
)

;; Match records
(define-map matches
  uint
  {
    donation-id: uint,
    donor: principal,
    recipient: principal,
    quantity: uint,
    claimed-at: uint,
    completed-at: (optional uint),
    is-completed: bool
  }
)

;; Donor statistics
(define-map donor-stats
  principal
  {
    total-weight-donated: uint,
    successful-donations: uint,
    cancelled-donations: uint,
    average-rating: uint
  }
)

;; Recipient statistics
(define-map recipient-stats
  principal
  {
    total-weight-received: uint,
    successful-pickups: uint,
    missed-pickups: uint,
    average-rating: uint
  }
)

;; Public Functions

;; Register as a donor
(define-public (register-donor (business-name (string-ascii 100)) (contact-info (string-ascii 100)) (location (string-ascii 100)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (> (len business-name) u0) err-invalid-input)
    (asserts! (> (len location) u0) err-invalid-input)
    (asserts! (is-none (map-get? donors caller)) err-already-exists)
    (map-set donors caller {
      business-name: business-name,
      contact-info: contact-info,
      location: location,
      total-donations: u0,
      reputation-score: u100,
      is-active: true,
      registered-at: stacks-block-height
    })
    (map-set donor-stats caller {
      total-weight-donated: u0,
      successful-donations: u0,
      cancelled-donations: u0,
      average-rating: u0
    })
    (ok true)
  )
)

;; Register as a recipient
(define-public (register-recipient (organization-name (string-ascii 100)) (recipient-type (string-ascii 50)) (capacity uint))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (> (len organization-name) u0) err-invalid-input)
    (asserts! (> capacity u0) err-invalid-input)
    (asserts! (is-none (map-get? recipients caller)) err-already-exists)
    (map-set recipients caller {
      organization-name: organization-name,
      recipient-type: recipient-type,
      capacity: capacity,
      total-received: u0,
      reputation-score: u100,
      is-verified: false,
      registered-at: stacks-block-height
    })
    (map-set recipient-stats caller {
      total-weight-received: u0,
      successful-pickups: u0,
      missed-pickups: u0,
      average-rating: u0
    })
    (ok true)
  )
)

;; List a food donation
(define-public (list-donation (food-category uint) (quantity uint) (description (string-ascii 200)) (expiration-block uint) (location-details (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (donation-id (+ (var-get donation-counter) u1))
      (donor-info (unwrap! (map-get? donors caller) err-not-found))
    )
    (asserts! (get is-active donor-info) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-quantity)
    (asserts! (and (>= food-category category-produce) (<= food-category category-other)) err-invalid-input)
    (asserts! (> expiration-block stacks-block-height) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (map-set donations donation-id {
      donor: caller,
      food-category: food-category,
      quantity: quantity,
      description: description,
      expiration-block: expiration-block,
      status: status-available,
      listed-at: stacks-block-height,
      location-details: location-details
    })
    (map-set donors caller (merge donor-info {total-donations: (+ (get total-donations donor-info) u1)}))
    (var-set donation-counter donation-id)
    (ok donation-id)
  )
)

;; Claim a donation
(define-public (claim-donation (donation-id uint))
  (let
    (
      (caller tx-sender)
      (donation-info (unwrap! (map-get? donations donation-id) err-not-found))
      (recipient-info (unwrap! (map-get? recipients caller) err-not-found))
      (match-id (+ (var-get match-counter) u1))
    )
    (asserts! (get is-verified recipient-info) err-unauthorized)
    (asserts! (is-eq (get status donation-info) status-available) err-not-available)
    (asserts! (>= (get capacity recipient-info) (get quantity donation-info)) err-insufficient-capacity)
    (asserts! (< stacks-block-height (get expiration-block donation-info)) err-invalid-status)
    (map-set donations donation-id (merge donation-info {status: status-claimed}))
    (map-set matches match-id {
      donation-id: donation-id,
      donor: (get donor donation-info),
      recipient: caller,
      quantity: (get quantity donation-info),
      claimed-at: stacks-block-height,
      completed-at: none,
      is-completed: false
    })
    (var-set match-counter match-id)
    (ok match-id)
  )
)

;; Complete a donation pickup
(define-public (complete-donation (match-id uint))
  (let
    (
      (caller tx-sender)
      (match-info (unwrap! (map-get? matches match-id) err-not-found))
      (donation-info (unwrap! (map-get? donations (get donation-id match-info)) err-not-found))
      (donor-info (unwrap! (map-get? donors (get donor match-info)) err-not-found))
      (recipient-info (unwrap! (map-get? recipients (get recipient match-info)) err-not-found))
      (donor-statistics (unwrap! (map-get? donor-stats (get donor match-info)) err-not-found))
      (recipient-statistics (unwrap! (map-get? recipient-stats (get recipient match-info)) err-not-found))
    )
    (asserts! (or (is-eq caller (get donor match-info)) (is-eq caller (get recipient match-info))) err-unauthorized)
    (asserts! (is-eq (get status donation-info) status-claimed) err-invalid-status)
    (asserts! (not (get is-completed match-info)) err-already-claimed)
    (map-set donations (get donation-id match-info) (merge donation-info {status: status-completed}))
    (map-set matches match-id (merge match-info {
      completed-at: (some stacks-block-height),
      is-completed: true
    }))
    (map-set recipients (get recipient match-info) (merge recipient-info {
      total-received: (+ (get total-received recipient-info) (get quantity match-info)),
      reputation-score: (+ (get reputation-score recipient-info) u5)
    }))
    (map-set donor-stats (get donor match-info) (merge donor-statistics {
      total-weight-donated: (+ (get total-weight-donated donor-statistics) (get quantity match-info)),
      successful-donations: (+ (get successful-donations donor-statistics) u1)
    }))
    (map-set recipient-stats (get recipient match-info) (merge recipient-statistics {
      total-weight-received: (+ (get total-weight-received recipient-statistics) (get quantity match-info)),
      successful-pickups: (+ (get successful-pickups recipient-statistics) u1)
    }))
    (var-set total-food-redistributed (+ (var-get total-food-redistributed) (get quantity match-info)))
    (ok true)
  )
)

;; Cancel a donation
(define-public (cancel-donation (donation-id uint))
  (let
    (
      (caller tx-sender)
      (donation-info (unwrap! (map-get? donations donation-id) err-not-found))
      (donor-statistics (unwrap! (map-get? donor-stats caller) err-not-found))
    )
    (asserts! (is-eq caller (get donor donation-info)) err-unauthorized)
    (asserts! (is-eq (get status donation-info) status-available) err-invalid-status)
    (map-set donations donation-id (merge donation-info {status: status-cancelled}))
    (map-set donor-stats caller (merge donor-statistics {
      cancelled-donations: (+ (get cancelled-donations donor-statistics) u1)
    }))
    (ok true)
  )
)

;; Verify a recipient (admin only)
(define-public (verify-recipient (recipient principal))
  (let
    (
      (recipient-info (unwrap! (map-get? recipients recipient) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set recipients recipient (merge recipient-info {is-verified: true}))
    (ok true)
  )
)

;; Update donor status
(define-public (update-donor-status (is-active bool))
  (let
    (
      (caller tx-sender)
      (donor-info (unwrap! (map-get? donors caller) err-not-found))
    )
    (map-set donors caller (merge donor-info {is-active: is-active}))
    (ok true)
  )
)

;; Update recipient capacity
(define-public (update-recipient-capacity (new-capacity uint))
  (let
    (
      (caller tx-sender)
      (recipient-info (unwrap! (map-get? recipients caller) err-not-found))
    )
    (asserts! (> new-capacity u0) err-invalid-input)
    (map-set recipients caller (merge recipient-info {capacity: new-capacity}))
    (ok true)
  )
)

;; Read-only functions

;; Get donor information
(define-read-only (get-donor (donor principal))
  (ok (map-get? donors donor))
)

;; Get recipient information
(define-read-only (get-recipient (recipient principal))
  (ok (map-get? recipients recipient))
)

;; Get donation details
(define-read-only (get-donation (donation-id uint))
  (ok (map-get? donations donation-id))
)

;; Get match details
(define-read-only (get-match (match-id uint))
  (ok (map-get? matches match-id))
)

;; Get donor statistics
(define-read-only (get-donor-statistics (donor principal))
  (ok (map-get? donor-stats donor))
)

;; Get recipient statistics
(define-read-only (get-recipient-statistics (recipient principal))
  (ok (map-get? recipient-stats recipient))
)

;; Get total donations count
(define-read-only (get-donation-count)
  (ok (var-get donation-counter))
)

;; Get total matches count
(define-read-only (get-match-count)
  (ok (var-get match-counter))
)

;; Get total food redistributed
(define-read-only (get-total-food-redistributed)
  (ok (var-get total-food-redistributed))
)

;; Check if address is registered donor
(define-read-only (is-registered-donor (address principal))
  (ok (is-some (map-get? donors address)))
)

;; Check if address is registered recipient
(define-read-only (is-registered-recipient (address principal))
  (ok (is-some (map-get? recipients address)))
)

;; Check if donation is available
(define-read-only (is-donation-available (donation-id uint))
  (match (map-get? donations donation-id)
    donation (ok (and (is-eq (get status donation) status-available) (< stacks-block-height (get expiration-block donation))))
    (ok false)
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: wasteaid-core
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

