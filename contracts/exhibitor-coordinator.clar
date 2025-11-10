;; Trade Show Exhibitor Management Contract
;; Manages booth assignments, vendor contracts, setup scheduling, and payment processing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-insufficient-payment (err u105))
(define-constant err-booth-occupied (err u106))
(define-constant err-invalid-status (err u107))

;; Booth Status
(define-constant status-available u1)
(define-constant status-reserved u2)
(define-constant status-occupied u3)
(define-constant status-maintenance u4)

;; Payment Status
(define-constant payment-pending u1)
(define-constant payment-partial u2)
(define-constant payment-complete u3)
(define-constant payment-refunded u4)

;; Setup Status
(define-constant setup-scheduled u1)
(define-constant setup-in-progress u2)
(define-constant setup-completed u3)
(define-constant setup-cancelled u4)

;; Data Variables
(define-data-var exhibitor-counter uint u0)
(define-data-var booth-counter uint u0)
(define-data-var contract-counter uint u0)
(define-data-var payment-counter uint u0)
(define-data-var setup-counter uint u0)
(define-data-var total-revenue uint u0)

;; Data Maps

;; Exhibitor Registry
(define-map exhibitors
  { exhibitor-id: uint }
  {
    company-name: (string-ascii 100),
    contact-email: (string-ascii 100),
    industry: (string-ascii 50),
    registered-date: uint,
    active: bool,
    total-events: uint,
    booth-assigned: bool
  }
)

;; Booth Assignments
(define-map booths
  { booth-id: uint }
  {
    booth-number: (string-ascii 20),
    size-sqft: uint,
    location: (string-ascii 100),
    exhibitor-id: uint,
    status: uint,
    rental-fee: uint,
    amenities: (string-ascii 200),
    assignment-date: uint
  }
)

;; Vendor Contracts
(define-map contracts
  { contract-id: uint }
  {
    exhibitor-id: uint,
    booth-id: uint,
    start-date: uint,
    end-date: uint,
    total-fee: uint,
    deposit-required: uint,
    special-requirements: (string-ascii 300),
    signed-date: uint,
    contract-status: bool
  }
)

;; Payment Records
(define-map payments
  { payment-id: uint }
  {
    exhibitor-id: uint,
    contract-id: uint,
    amount: uint,
    payment-date: uint,
    payment-method: (string-ascii 50),
    payment-status: uint,
    processed-by: principal
  }
)

;; Setup Schedules
(define-map setup-schedules
  { schedule-id: uint }
  {
    exhibitor-id: uint,
    booth-id: uint,
    setup-start-time: uint,
    setup-duration-hours: uint,
    teardown-time: uint,
    status: uint,
    special-equipment: (string-ascii 200),
    completed: bool
  }
)

;; Booth Amenities Tracking
(define-map booth-amenities
  { booth-id: uint, amenity-name: (string-ascii 50) }
  {
    quantity: uint,
    added-date: uint,
    cost: uint
  }
)

;; Refund Requests
(define-map refund-requests
  { request-id: uint }
  {
    exhibitor-id: uint,
    payment-id: uint,
    amount: uint,
    reason: (string-ascii 300),
    request-date: uint,
    approved: bool,
    processed: bool,
    processed-date: uint
  }
)

;; Public Functions

;; Register a new exhibitor
(define-public (register-exhibitor (company-name (string-ascii 100)) (contact-email (string-ascii 100)) (industry (string-ascii 50)))
  (let
    (
      (new-exhibitor-id (+ (var-get exhibitor-counter) u1))
    )
    (asserts! (> (len company-name) u0) err-invalid-input)
    (asserts! (> (len contact-email) u0) err-invalid-input)
    
    (map-set exhibitors
      { exhibitor-id: new-exhibitor-id }
      {
        company-name: company-name,
        contact-email: contact-email,
        industry: industry,
        registered-date: stacks-block-height,
        active: true,
        total-events: u0,
        booth-assigned: false
      }
    )
    
    (var-set exhibitor-counter new-exhibitor-id)
    (ok new-exhibitor-id)
  )
)

;; Create a new booth
(define-public (create-booth (booth-number (string-ascii 20)) (size-sqft uint) (location (string-ascii 100)) (rental-fee uint))
  (let
    (
      (new-booth-id (+ (var-get booth-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> size-sqft u0) err-invalid-input)
    (asserts! (> rental-fee u0) err-invalid-input)
    
    (map-set booths
      { booth-id: new-booth-id }
      {
        booth-number: booth-number,
        size-sqft: size-sqft,
        location: location,
        exhibitor-id: u0,
        status: status-available,
        rental-fee: rental-fee,
        amenities: "",
        assignment-date: u0
      }
    )
    
    (var-set booth-counter new-booth-id)
    (ok new-booth-id)
  )
)

;; Assign booth to exhibitor
(define-public (assign-booth (exhibitor-id uint) (booth-id uint))
  (let
    (
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
      (booth (unwrap! (map-get? booths { booth-id: booth-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active exhibitor) err-unauthorized)
    (asserts! (is-eq (get status booth) status-available) err-booth-occupied)
    
    (map-set booths
      { booth-id: booth-id }
      (merge booth {
        exhibitor-id: exhibitor-id,
        status: status-reserved,
        assignment-date: stacks-block-height
      })
    )
    
    (map-set exhibitors
      { exhibitor-id: exhibitor-id }
      (merge exhibitor {
        booth-assigned: true,
        total-events: (+ (get total-events exhibitor) u1)
      })
    )
    
    (ok true)
  )
)

;; Create vendor contract
(define-public (create-contract (exhibitor-id uint) (booth-id uint) (start-date uint) (end-date uint) (total-fee uint) (deposit-required uint) (special-requirements (string-ascii 300)))
  (let
    (
      (new-contract-id (+ (var-get contract-counter) u1))
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
      (booth (unwrap! (map-get? booths { booth-id: booth-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get active exhibitor) err-unauthorized)
    (asserts! (is-eq (get exhibitor-id booth) exhibitor-id) err-unauthorized)
    (asserts! (> end-date start-date) err-invalid-input)
    (asserts! (> total-fee u0) err-invalid-input)
    (asserts! (<= deposit-required total-fee) err-invalid-input)
    
    (map-set contracts
      { contract-id: new-contract-id }
      {
        exhibitor-id: exhibitor-id,
        booth-id: booth-id,
        start-date: start-date,
        end-date: end-date,
        total-fee: total-fee,
        deposit-required: deposit-required,
        special-requirements: special-requirements,
        signed-date: stacks-block-height,
        contract-status: true
      }
    )
    
    (var-set contract-counter new-contract-id)
    (ok new-contract-id)
  )
)

;; Process payment
(define-public (process-payment (exhibitor-id uint) (contract-id uint) (amount uint) (payment-method (string-ascii 50)))
  (let
    (
      (new-payment-id (+ (var-get payment-counter) u1))
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
      (contract (unwrap! (map-get? contracts { contract-id: contract-id }) err-not-found))
    )
    (asserts! (get active exhibitor) err-unauthorized)
    (asserts! (is-eq (get exhibitor-id contract) exhibitor-id) err-unauthorized)
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (get contract-status contract) err-invalid-status)
    
    (map-set payments
      { payment-id: new-payment-id }
      {
        exhibitor-id: exhibitor-id,
        contract-id: contract-id,
        amount: amount,
        payment-date: stacks-block-height,
        payment-method: payment-method,
        payment-status: payment-complete,
        processed-by: tx-sender
      }
    )
    
    ;; Update total revenue
    (var-set total-revenue (+ (var-get total-revenue) amount))
    (var-set payment-counter new-payment-id)
    
    (ok new-payment-id)
  )
)

;; Schedule setup
(define-public (schedule-setup (exhibitor-id uint) (booth-id uint) (setup-start-time uint) (duration-hours uint) (special-equipment (string-ascii 200)))
  (let
    (
      (new-schedule-id (+ (var-get setup-counter) u1))
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
      (booth (unwrap! (map-get? booths { booth-id: booth-id }) err-not-found))
    )
    (asserts! (get active exhibitor) err-unauthorized)
    (asserts! (is-eq (get exhibitor-id booth) exhibitor-id) err-unauthorized)
    (asserts! (> duration-hours u0) err-invalid-input)
    (asserts! (> setup-start-time stacks-block-height) err-invalid-input)
    
    (map-set setup-schedules
      { schedule-id: new-schedule-id }
      {
        exhibitor-id: exhibitor-id,
        booth-id: booth-id,
        setup-start-time: setup-start-time,
        setup-duration-hours: duration-hours,
        teardown-time: u0,
        status: setup-scheduled,
        special-equipment: special-equipment,
        completed: false
      }
    )
    
    (var-set setup-counter new-schedule-id)
    (ok new-schedule-id)
  )
)

;; Confirm setup completion
(define-public (confirm-setup-completion (schedule-id uint))
  (let
    (
      (schedule (unwrap! (map-get? setup-schedules { schedule-id: schedule-id }) err-not-found))
      (booth (unwrap! (map-get? booths { booth-id: (get booth-id schedule) }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status schedule) setup-in-progress) err-invalid-status)
    
    (map-set setup-schedules
      { schedule-id: schedule-id }
      (merge schedule {
        status: setup-completed,
        completed: true
      })
    )
    
    (map-set booths
      { booth-id: (get booth-id schedule) }
      (merge booth {
        status: status-occupied
      })
    )
    
    (ok true)
  )
)

;; Update setup status
(define-public (update-setup-status (schedule-id uint) (new-status uint))
  (let
    (
      (schedule (unwrap! (map-get? setup-schedules { schedule-id: schedule-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-status setup-scheduled) (<= new-status setup-cancelled)) err-invalid-input)
    
    (map-set setup-schedules
      { schedule-id: schedule-id }
      (merge schedule { status: new-status })
    )
    (ok true)
  )
)

;; Add booth amenity
(define-public (add-booth-amenity (booth-id uint) (amenity-name (string-ascii 50)) (quantity uint) (cost uint))
  (let
    (
      (booth (unwrap! (map-get? booths { booth-id: booth-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> quantity u0) err-invalid-input)
    
    (map-set booth-amenities
      { booth-id: booth-id, amenity-name: amenity-name }
      {
        quantity: quantity,
        added-date: stacks-block-height,
        cost: cost
      }
    )
    (ok true)
  )
)

;; Update booth status
(define-public (update-booth-status (booth-id uint) (new-status uint))
  (let
    (
      (booth (unwrap! (map-get? booths { booth-id: booth-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= new-status status-available) (<= new-status status-maintenance)) err-invalid-input)
    
    (map-set booths
      { booth-id: booth-id }
      (merge booth { status: new-status })
    )
    (ok true)
  )
)

;; Request refund
(define-public (request-refund (exhibitor-id uint) (payment-id uint) (amount uint) (reason (string-ascii 300)))
  (let
    (
      (new-request-id (+ (var-get payment-counter) u1000))
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
      (payment (unwrap! (map-get? payments { payment-id: payment-id }) err-not-found))
    )
    (asserts! (get active exhibitor) err-unauthorized)
    (asserts! (is-eq (get exhibitor-id payment) exhibitor-id) err-unauthorized)
    (asserts! (> amount u0) err-invalid-input)
    (asserts! (<= amount (get amount payment)) err-invalid-input)
    
    (map-set refund-requests
      { request-id: new-request-id }
      {
        exhibitor-id: exhibitor-id,
        payment-id: payment-id,
        amount: amount,
        reason: reason,
        request-date: stacks-block-height,
        approved: false,
        processed: false,
        processed-date: u0
      }
    )
    (ok new-request-id)
  )
)

;; Process refund (owner only)
(define-public (process-refund (request-id uint) (approved bool))
  (let
    (
      (request (unwrap! (map-get? refund-requests { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get processed request)) err-already-exists)
    
    (map-set refund-requests
      { request-id: request-id }
      (merge request {
        approved: approved,
        processed: true,
        processed-date: stacks-block-height
      })
    )
    
    ;; Update revenue if approved
    (if approved
      (var-set total-revenue (- (var-get total-revenue) (get amount request)))
      true
    )
    
    (ok true)
  )
)

;; Cancel exhibitor registration
(define-public (cancel-registration (exhibitor-id uint))
  (let
    (
      (exhibitor (unwrap! (map-get? exhibitors { exhibitor-id: exhibitor-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set exhibitors
      { exhibitor-id: exhibitor-id }
      (merge exhibitor { active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-exhibitor-info (exhibitor-id uint))
  (ok (map-get? exhibitors { exhibitor-id: exhibitor-id }))
)

(define-read-only (get-booth-info (booth-id uint))
  (ok (map-get? booths { booth-id: booth-id }))
)

(define-read-only (get-contract-details (contract-id uint))
  (ok (map-get? contracts { contract-id: contract-id }))
)

(define-read-only (get-payment-info (payment-id uint))
  (ok (map-get? payments { payment-id: payment-id }))
)

(define-read-only (get-setup-schedule (schedule-id uint))
  (ok (map-get? setup-schedules { schedule-id: schedule-id }))
)

(define-read-only (get-booth-amenity (booth-id uint) (amenity-name (string-ascii 50)))
  (ok (map-get? booth-amenities { booth-id: booth-id, amenity-name: amenity-name }))
)

(define-read-only (get-refund-request (request-id uint))
  (ok (map-get? refund-requests { request-id: request-id }))
)

(define-read-only (get-total-exhibitors)
  (ok (var-get exhibitor-counter))
)

(define-read-only (get-total-booths)
  (ok (var-get booth-counter))
)

(define-read-only (get-total-contracts)
  (ok (var-get contract-counter))
)

(define-read-only (get-total-payments)
  (ok (var-get payment-counter))
)

(define-read-only (get-total-revenue)
  (ok (var-get total-revenue))
)

(define-read-only (get-total-setups)
  (ok (var-get setup-counter))
)

;; title: exhibitor-coordinator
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

