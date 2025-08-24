;; FarmTrace Agriculture Supply Chain Management Contract
;; Track products from farm to consumer with full transparency

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-product-not-found (err u102))
(define-constant err-invalid-stage (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-already-exists (err u105))

;; Product stages enum
(define-constant STAGE-PLANTED u1)
(define-constant STAGE-HARVESTED u2)
(define-constant STAGE-PROCESSED u3)
(define-constant STAGE-PACKAGED u4)
(define-constant STAGE-SHIPPED u5)
(define-constant STAGE-DELIVERED u6)

;; Data Variables
(define-data-var next-product-id uint u1)
(define-data-var total-products uint u0)

;; Maps
(define-map authorized-actors principal {role: (string-ascii 16), active: bool})
(define-map products
  uint
  {
    name: (string-ascii 32),
    category: (string-ascii 16),
    farmer: principal,
    origin-location: (string-ascii 32),
    planted-date: uint,
    current-stage: uint,
    current-owner: principal,
    quality-score: uint,
    organic-certified: bool,
    created-at: uint
  })

(define-map product-history
  {product-id: uint, stage: uint}
  {
    actor: principal,
    location: (string-ascii 32),
    timestamp: uint,
    temperature: uint,
    humidity: uint,
    notes: (string-ascii 128),
    verified: bool
  })

(define-map farmer-products principal (list 100 uint))
(define-map quality-inspections {product-id: uint, inspector: principal} 
  {score: uint, timestamp: uint, notes: (string-ascii 128)})

;; Public Functions

;; Initialize contract
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-actors contract-owner {role: "admin", active: true})
    (ok true)))

;; Add authorized actor (farmers, processors, distributors, etc.)
(define-public (add-actor (actor principal) (role (string-ascii 16)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> (len role) u0) err-invalid-data)
    (asserts! (<= (len role) u16) err-invalid-data)
    (map-set authorized-actors actor {role: role, active: true})
    (print {action: "actor-added", actor: actor, role: role})
    (ok true)))

;; Create new product (farmers only)
(define-public (create-product 
  (name (string-ascii 32)) 
  (category (string-ascii 16)) 
  (origin-location (string-ascii 32))
  (organic-certified bool))
  (let ((product-id (var-get next-product-id))
        (actor-info (unwrap! (map-get? authorized-actors tx-sender) err-not-authorized)))
    (asserts! (is-eq (get role actor-info) "farmer") err-not-authorized)
    (asserts! (> (len name) u0) err-invalid-data)
    (asserts! (> (len category) u0) err-invalid-data)
    (asserts! (> (len origin-location) u0) err-invalid-data)
    (asserts! (<= (len origin-location) u32) err-invalid-data)
    
    ;; Create product
    (map-set products product-id {
      name: name,
      category: category,
      farmer: tx-sender,
      origin-location: origin-location,
      planted-date: block-height,
      current-stage: STAGE-PLANTED,
      current-owner: tx-sender,
      quality-score: u0,
      organic-certified: organic-certified,
      created-at: block-height
    })
    
    ;; Record planting stage
    (map-set product-history {product-id: product-id, stage: STAGE-PLANTED} {
      actor: tx-sender,
      location: origin-location,
      timestamp: block-height,
      temperature: u20,
      humidity: u60,
      notes: "Product planted and registered",
      verified: true
    })
    
    ;; Update farmer's product list
    (map-set farmer-products tx-sender
      (unwrap-panic (as-max-len? (append (get-farmer-products tx-sender) product-id) u100)))
    
    (var-set next-product-id (+ product-id u1))
    (var-set total-products (+ (var-get total-products) u1))
    
    (print {action: "product-created", product-id: product-id, name: name, farmer: tx-sender})
    (ok product-id)))

;; Update product stage
(define-public (update-stage 
  (product-id uint) 
  (new-stage uint) 
  (location (string-ascii 32))
  (temperature uint)
  (humidity uint)
  (notes (string-ascii 128)))
  (let ((product (unwrap! (map-get? products product-id) err-product-not-found))
        (actor-info (unwrap! (map-get? authorized-actors tx-sender) err-not-authorized)))
    (asserts! (get active actor-info) err-not-authorized)
    (asserts! (> new-stage (get current-stage product)) err-invalid-stage)
    (asserts! (<= new-stage STAGE-DELIVERED) err-invalid-stage)
    (asserts! (> (len location) u0) err-invalid-data)
    (asserts! (<= temperature u50) err-invalid-data) ;; reasonable temp limit
    (asserts! (<= humidity u100) err-invalid-data) ;; humidity percentage
    (asserts! (<= (len notes) u128) err-invalid-data)
    
    ;; Update product stage and owner
    (map-set products product-id (merge product {
      current-stage: new-stage,
      current-owner: tx-sender
    }))
    
    ;; Record stage history
    (map-set product-history {product-id: product-id, stage: new-stage} {
      actor: tx-sender,
      location: location,
      timestamp: block-height,
      temperature: temperature,
      humidity: humidity,
      notes: notes,
      verified: true
    })
    
    (print {action: "stage-updated", product-id: product-id, new-stage: new-stage, actor: tx-sender})
    (ok true)))

;; Transfer product ownership
(define-public (transfer-ownership (product-id uint) (new-owner principal))
  (let ((product (unwrap! (map-get? products product-id) err-product-not-found)))
    (asserts! (is-eq tx-sender (get current-owner product)) err-not-authorized)
    (asserts! (is-some (map-get? authorized-actors new-owner)) err-not-authorized)
    
    (map-set products product-id (merge product {current-owner: new-owner}))
    (print {action: "ownership-transferred", product-id: product-id, from: tx-sender, to: new-owner})
    (ok true)))

;; Record quality inspection
(define-public (quality-inspection (product-id uint) (score uint) (notes (string-ascii 128)))
  (let ((product (unwrap! (map-get? products product-id) err-product-not-found))
        (actor-info (unwrap! (map-get? authorized-actors tx-sender) err-not-authorized))
        (inspection-key {product-id: product-id, inspector: tx-sender}))
    (asserts! (is-eq (get role actor-info) "inspector") err-not-authorized)
    (asserts! (<= score u100) err-invalid-data)
    (asserts! (> product-id u0) err-invalid-data)
    (asserts! (<= (len notes) u128) err-invalid-data)
    
    ;; Record inspection
    (map-set quality-inspections inspection-key {
      score: score,
      timestamp: block-height,
      notes: notes
    })
    
    ;; Update product quality score
    (map-set products product-id (merge product {quality-score: score}))
    
    (print {action: "quality-inspected", product-id: product-id, inspector: tx-sender, score: score})
    (ok true)))

;; Batch update for multiple products (processors/distributors)
(define-public (batch-stage-update (product-ids (list 10 uint)) (new-stage uint) (location (string-ascii 32)))
  (let ((actor-info (unwrap! (map-get? authorized-actors tx-sender) err-not-authorized)))
    (asserts! (get active actor-info) err-not-authorized)
    (fold batch-update-helper product-ids {stage: new-stage, location: location, actor: tx-sender})
    (print {action: "batch-updated", products: product-ids, stage: new-stage, actor: tx-sender})
    (ok true)))

;; Helper function for batch updates
(define-private (batch-update-helper (product-id uint) (context {stage: uint, location: (string-ascii 32), actor: principal}))
  (match (map-get? products product-id)
    product (begin
      (map-set products product-id (merge product {
        current-stage: (get stage context),
        current-owner: (get actor context)
      }))
      (map-set product-history {product-id: product-id, stage: (get stage context)} {
        actor: (get actor context),
        location: (get location context),
        timestamp: block-height,
        temperature: u25,
        humidity: u50,
        notes: "Batch processing update",
        verified: true
      })
      context)
    context))

;; Read-only Functions

;; Check if principal is authorized actor
(define-read-only (is-authorized-actor (actor principal))
  (match (map-get? authorized-actors actor)
    actor-data (get active actor-data)
    false))

;; Get actor role
(define-read-only (get-actor-role (actor principal))
  (match (map-get? authorized-actors actor)
    actor-data (get role actor-data)
    "none"))

;; Get product details
(define-read-only (get-product (product-id uint))
  (map-get? products product-id))

;; Get product stage history
(define-read-only (get-stage-history (product-id uint) (stage uint))
  (map-get? product-history {product-id: product-id, stage: stage}))

;; Get complete product journey
(define-read-only (get-product-journey (product-id uint))
  {
    planted: (map-get? product-history {product-id: product-id, stage: STAGE-PLANTED}),
    harvested: (map-get? product-history {product-id: product-id, stage: STAGE-HARVESTED}),
    processed: (map-get? product-history {product-id: product-id, stage: STAGE-PROCESSED}),
    packaged: (map-get? product-history {product-id: product-id, stage: STAGE-PACKAGED}),
    shipped: (map-get? product-history {product-id: product-id, stage: STAGE-SHIPPED}),
    delivered: (map-get? product-history {product-id: product-id, stage: STAGE-DELIVERED})
  })

;; Get farmer's products
(define-read-only (get-farmer-products (farmer principal))
  (default-to (list) (map-get? farmer-products farmer)))

;; Get quality inspection results
(define-read-only (get-quality-inspection (product-id uint) (inspector principal))
  (map-get? quality-inspections {product-id: product-id, inspector: inspector}))

;; Verify product authenticity
(define-read-only (verify-product-authenticity (product-id uint))
  (match (map-get? products product-id)
    product {
      exists: true,
      farmer: (some (get farmer product)),
      origin: (some (get origin-location product)),
      organic: (get organic-certified product),
      quality-score: (get quality-score product),
      current-stage: (get current-stage product),
      verified-at: block-height
    }
    {
      exists: false,
      farmer: none,
      origin: none,
      organic: false,
      quality-score: u0,
      current-stage: u0,
      verified-at: block-height
    }))

;; Get supply chain statistics
(define-read-only (get-supply-chain-stats)
  {
    total-products: (var-get total-products),
    next-product-id: (var-get next-product-id)
  })