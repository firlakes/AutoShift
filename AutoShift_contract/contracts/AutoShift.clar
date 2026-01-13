;; title: AutoShift
;; version: 1.0.0
;; summary: Autonomous mobility protocol tracking self-driving tech adoption
;; description: A comprehensive smart contract for tracking autonomous vehicle adoption,
;;              vehicle autonomy levels, and transportation infrastructure development

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-autonomy-level (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))

;; Autonomy levels (SAE International standards)
(define-constant autonomy-level-0 u0) ;; No Automation
(define-constant autonomy-level-1 u1) ;; Driver Assistance
(define-constant autonomy-level-2 u2) ;; Partial Automation
(define-constant autonomy-level-3 u3) ;; Conditional Automation
(define-constant autonomy-level-4 u4) ;; High Automation
(define-constant autonomy-level-5 u5) ;; Full Automation

;; data vars
;;
(define-data-var total-vehicles uint u0)
(define-data-var total-infrastructure-projects uint u0)
(define-data-var total-manufacturers uint u0)

;; data maps
;;

;; Vehicle registry mapping vehicle-id to vehicle data
(define-map vehicles
  { vehicle-id: uint }
  {
    manufacturer: principal,
    model: (string-ascii 50),
    autonomy-level: uint,
    registration-date: uint,
    last-updated: uint,
    miles-driven: uint,
    active: bool
  }
)

;; Manufacturer registry
(define-map manufacturers
  { manufacturer: principal }
  {
    name: (string-ascii 100),
    registration-date: uint,
    total-vehicles: uint,
    certified: bool
  }
)

;; Infrastructure projects tracking
(define-map infrastructure-projects
  { project-id: uint }
  {
    creator: principal,
    name: (string-ascii 100),
    location: (string-ascii 100),
    project-type: (string-ascii 50), ;; e.g., "charging-station", "smart-road", "5g-network"
    status: (string-ascii 20), ;; "planned", "in-progress", "completed"
    start-date: uint,
    completion-date: (optional uint),
    budget: uint
  }
)

;; Technology adoption metrics
(define-map adoption-metrics
  { metric-id: uint }
  {
    recorder: principal,
    metric-type: (string-ascii 50), ;; e.g., "market-penetration", "safety-incidents", "efficiency"
    value: uint,
    timestamp: uint,
    region: (string-ascii 50)
  }
)

;; Vehicle operators/owners
(define-map vehicle-ownership
  { vehicle-id: uint }
  { owner: principal }
)

;; Autonomy level progression tracking
(define-map autonomy-upgrades
  { vehicle-id: uint, upgrade-id: uint }
  {
    previous-level: uint,
    new-level: uint,
    upgrade-date: uint,
    verified-by: principal
  }
)

;; public functions
;;

;; Register a new manufacturer
(define-public (register-manufacturer (name (string-ascii 100)))
  (let
    (
      (manufacturer tx-sender)
    )
    (asserts! (is-none (map-get? manufacturers { manufacturer: manufacturer })) err-already-exists)
    (map-set manufacturers
      { manufacturer: manufacturer }
      {
        name: name,
        registration-date: stacks-block-height,
        total-vehicles: u0,
        certified: false
      }
    )
    (var-set total-manufacturers (+ (var-get total-manufacturers) u1))
    (ok true)
  )
)

;; Certify a manufacturer (owner only)
(define-public (certify-manufacturer (manufacturer principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (map-get? manufacturers { manufacturer: manufacturer })) err-not-found)
    (map-set manufacturers
      { manufacturer: manufacturer }
      (merge (unwrap-panic (map-get? manufacturers { manufacturer: manufacturer }))
        { certified: true }
      )
    )
    (ok true)
  )
)

;; Register a new autonomous vehicle
(define-public (register-vehicle
    (vehicle-id uint)
    (model (string-ascii 50))
    (autonomy-level uint)
  )
  (let
    (
      (manufacturer tx-sender)
      (manufacturer-data (map-get? manufacturers { manufacturer: manufacturer }))
    )
    (asserts! (is-some manufacturer-data) err-unauthorized)
    (asserts! (is-none (map-get? vehicles { vehicle-id: vehicle-id })) err-already-exists)
    (asserts! (<= autonomy-level autonomy-level-5) err-invalid-autonomy-level)

    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        manufacturer: manufacturer,
        model: model,
        autonomy-level: autonomy-level,
        registration-date: stacks-block-height,
        last-updated: stacks-block-height,
        miles-driven: u0,
        active: true
      }
    )

    (map-set vehicle-ownership
      { vehicle-id: vehicle-id }
      { owner: manufacturer }
    )

    ;; Update manufacturer's vehicle count
    (map-set manufacturers
      { manufacturer: manufacturer }
      (merge (unwrap-panic manufacturer-data)
        { total-vehicles: (+ (get total-vehicles (unwrap-panic manufacturer-data)) u1) }
      )
    )

    (var-set total-vehicles (+ (var-get total-vehicles) u1))
    (ok vehicle-id)
  )
)

;; Transfer vehicle ownership
(define-public (transfer-vehicle (vehicle-id uint) (new-owner principal))
  (let
    (
      (ownership (unwrap! (map-get? vehicle-ownership { vehicle-id: vehicle-id }) err-not-found))
      (current-owner (get owner ownership))
    )
    (asserts! (is-eq tx-sender current-owner) err-unauthorized)
    (map-set vehicle-ownership
      { vehicle-id: vehicle-id }
      { owner: new-owner }
    )
    (ok true)
  )
)

;; Upgrade vehicle autonomy level
(define-public (upgrade-autonomy-level
    (vehicle-id uint)
    (new-level uint)
    (upgrade-id uint)
  )
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (current-level (get autonomy-level vehicle))
    )
    (asserts! (is-eq tx-sender (get manufacturer vehicle)) err-unauthorized)
    (asserts! (<= new-level autonomy-level-5) err-invalid-autonomy-level)
    (asserts! (> new-level current-level) err-invalid-autonomy-level)

    ;; Update vehicle autonomy level
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle
        {
          autonomy-level: new-level,
          last-updated: stacks-block-height
        }
      )
    )

    ;; Record the upgrade
    (map-set autonomy-upgrades
      { vehicle-id: vehicle-id, upgrade-id: upgrade-id }
      {
        previous-level: current-level,
        new-level: new-level,
        upgrade-date: stacks-block-height,
        verified-by: tx-sender
      }
    )

    (ok true)
  )
)

;; Update vehicle mileage
(define-public (update-mileage (vehicle-id uint) (miles uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (ownership (unwrap! (map-get? vehicle-ownership { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner ownership)) err-unauthorized)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle
        {
          miles-driven: miles,
          last-updated: stacks-block-height
        }
      )
    )
    (ok true)
  )
)

;; Create infrastructure project
(define-public (create-infrastructure-project
    (project-id uint)
    (name (string-ascii 100))
    (location (string-ascii 100))
    (project-type (string-ascii 50))
    (budget uint)
  )
  (begin
    (asserts! (is-none (map-get? infrastructure-projects { project-id: project-id })) err-already-exists)
    (map-set infrastructure-projects
      { project-id: project-id }
      {
        creator: tx-sender,
        name: name,
        location: location,
        project-type: project-type,
        status: "planned",
        start-date: stacks-block-height,
        completion-date: none,
        budget: budget
      }
    )
    (var-set total-infrastructure-projects (+ (var-get total-infrastructure-projects) u1))
    (ok project-id)
  )
)

;; Update infrastructure project status
(define-public (update-project-status
    (project-id uint)
    (new-status (string-ascii 20))
  )
  (let
    (
      (project (unwrap! (map-get? infrastructure-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get creator project)) err-unauthorized)
    (map-set infrastructure-projects
      { project-id: project-id }
      (merge project
        {
          status: new-status,
          completion-date: (if (is-eq new-status "completed")
            (some stacks-block-height)
            (get completion-date project)
          )
        }
      )
    )
    (ok true)
  )
)

;; Record adoption metrics
(define-public (record-adoption-metric
    (metric-id uint)
    (metric-type (string-ascii 50))
    (value uint)
    (region (string-ascii 50))
  )
  (begin
    (map-set adoption-metrics
      { metric-id: metric-id }
      {
        recorder: tx-sender,
        metric-type: metric-type,
        value: value,
        timestamp: stacks-block-height,
        region: region
      }
    )
    (ok true)
  )
)

;; Deactivate a vehicle
(define-public (deactivate-vehicle (vehicle-id uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get manufacturer vehicle)) err-unauthorized)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { active: false })
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get vehicle details
(define-read-only (get-vehicle (vehicle-id uint))
  (ok (map-get? vehicles { vehicle-id: vehicle-id }))
)

;; Get vehicle owner
(define-read-only (get-vehicle-owner (vehicle-id uint))
  (ok (map-get? vehicle-ownership { vehicle-id: vehicle-id }))
)

;; Get manufacturer details
(define-read-only (get-manufacturer (manufacturer principal))
  (ok (map-get? manufacturers { manufacturer: manufacturer }))
)

;; Get infrastructure project details
(define-read-only (get-infrastructure-project (project-id uint))
  (ok (map-get? infrastructure-projects { project-id: project-id }))
)

;; Get adoption metric
(define-read-only (get-adoption-metric (metric-id uint))
  (ok (map-get? adoption-metrics { metric-id: metric-id }))
)

;; Get autonomy upgrade history
(define-read-only (get-autonomy-upgrade (vehicle-id uint) (upgrade-id uint))
  (ok (map-get? autonomy-upgrades { vehicle-id: vehicle-id, upgrade-id: upgrade-id }))
)

;; Get total vehicles registered
(define-read-only (get-total-vehicles)
  (ok (var-get total-vehicles))
)

;; Get total infrastructure projects
(define-read-only (get-total-infrastructure-projects)
  (ok (var-get total-infrastructure-projects))
)

;; Get total manufacturers
(define-read-only (get-total-manufacturers)
  (ok (var-get total-manufacturers))
)

;; Check if manufacturer is certified
(define-read-only (is-manufacturer-certified (manufacturer principal))
  (match (map-get? manufacturers { manufacturer: manufacturer })
    manufacturer-data (ok (get certified manufacturer-data))
    (ok false)
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
