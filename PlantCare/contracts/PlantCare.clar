;; PlantCare - Digital Garden Management Platform
;; A blockchain-based platform for plant care tracking, garden logs,
;; and botanical community rewards

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; Token constants
(define-constant token-name "PlantCare Growth Token")
(define-constant token-symbol "PGT")
(define-constant token-decimals u6)
(define-constant token-max-supply u25000000000) ;; 25k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-watering u1500000) ;; 1.5 PGT
(define-constant reward-tip u2500000) ;; 2.5 PGT
(define-constant reward-milestone u7000000) ;; 7 PGT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-plant-id uint u1)
(define-data-var next-log-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Gardener profiles
(define-map gardener-profiles
  principal
  {
    username: (string-ascii 24),
    garden-type: (string-ascii 12), ;; "indoor", "outdoor", "balcony", "greenhouse"
    plants-owned: uint,
    care-logs: uint,
    tips-shared: uint,
    gardener-level: uint, ;; 1-5
    join-date: uint
  }
)

;; Plant registry
(define-map plant-registry
  uint
  {
    plant-name: (string-ascii 32),
    species: (string-ascii 24),
    plant-type: (string-ascii 12), ;; "succulent", "flowering", "herb", "tree", "vine"
    care-difficulty: uint, ;; 1-5
    owner: principal,
    plant-age-days: uint,
    last-watered: uint,
    healthy: bool
  }
)

;; Care activities
(define-map care-logs
  uint
  {
    plant-id: uint,
    gardener: principal,
    activity: (string-ascii 12), ;; "watering", "pruning", "repotting", "fertilizing"
    notes: (string-ascii 64),
    care-date: uint
  }
)

;; Garden tips
(define-map garden-tips
  { plant-id: uint, tip-giver: principal }
  {
    tip-text: (string-ascii 128),
    tip-category: (string-ascii 12), ;; "watering", "lighting", "soil", "pests"
    helpful-votes: uint,
    tip-date: uint
  }
)

;; Gardener milestones
(define-map gardener-milestones
  { gardener: principal, milestone: (string-ascii 12) }
  {
    achievement-date: uint,
    plant-count: uint
  }
)

;; Helper function to get or create profile
(define-private (get-or-create-profile (gardener principal))
  (match (map-get? gardener-profiles gardener)
    profile profile
    {
      username: "",
      garden-type: "indoor",
      plants-owned: u0,
      care-logs: u0,
      tips-shared: u0,
      gardener-level: u1,
      join-date: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

;; Add plant to registry
(define-public (add-plant (plant-name (string-ascii 32)) (species (string-ascii 24)) (plant-type (string-ascii 12)) (care-difficulty uint) (plant-age-days uint))
  (let (
    (plant-id (var-get next-plant-id))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len plant-name) u0) err-invalid-input)
    (asserts! (> (len species) u0) err-invalid-input)
    (asserts! (and (>= care-difficulty u1) (<= care-difficulty u5)) err-invalid-input)
    
    (map-set plant-registry plant-id {
      plant-name: plant-name,
      species: species,
      plant-type: plant-type,
      care-difficulty: care-difficulty,
      owner: tx-sender,
      plant-age-days: plant-age-days,
      last-watered: u0,
      healthy: true
    })
    
    ;; Update profile
    (map-set gardener-profiles tx-sender
      (merge profile {plants-owned: (+ (get plants-owned profile) u1)})
    )
    
    (var-set next-plant-id (+ plant-id u1))
    (print {action: "plant-added", plant-id: plant-id, owner: tx-sender})
    (ok plant-id)
  )
)

;; Log care activity
(define-public (log-care (plant-id uint) (activity (string-ascii 12)) (notes (string-ascii 64)))
  (let (
    (log-id (var-get next-log-id))
    (plant (unwrap! (map-get? plant-registry plant-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-eq tx-sender (get owner plant)) err-unauthorized)
    (asserts! (> (len activity) u0) err-invalid-input)
    
    (map-set care-logs log-id {
      plant-id: plant-id,
      gardener: tx-sender,
      activity: activity,
      notes: notes,
      care-date: stacks-block-height
    })
    
    ;; Update plant if watering
    (if (is-eq activity "watering")
      (map-set plant-registry plant-id
        (merge plant {last-watered: stacks-block-height})
      )
      true
    )
    
    ;; Update profile
    (map-set gardener-profiles tx-sender
      (merge profile {
        care-logs: (+ (get care-logs profile) u1),
        gardener-level: (+ (get gardener-level profile) (/ (get care-difficulty plant) u10))
      })
    )
    
    ;; Award care tokens
    (try! (mint-tokens tx-sender reward-watering))
    
    (var-set next-log-id (+ log-id u1))
    (print {action: "care-logged", log-id: log-id, plant-id: plant-id})
    (ok log-id)
  )
)

;; Share garden tip
(define-public (share-tip (plant-id uint) (tip-text (string-ascii 128)) (tip-category (string-ascii 12)))
  (let (
    (plant (unwrap! (map-get? plant-registry plant-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len tip-text) u0) err-invalid-input)
    (asserts! (is-none (map-get? garden-tips {plant-id: plant-id, tip-giver: tx-sender})) err-already-exists)
    
    (map-set garden-tips {plant-id: plant-id, tip-giver: tx-sender} {
      tip-text: tip-text,
      tip-category: tip-category,
      helpful-votes: u0,
      tip-date: stacks-block-height
    })
    
    ;; Update profile
    (map-set gardener-profiles tx-sender
      (merge profile {tips-shared: (+ (get tips-shared profile) u1)})
    )
    
    ;; Award tip tokens
    (try! (mint-tokens tx-sender reward-tip))
    
    (print {action: "tip-shared", plant-id: plant-id, tip-giver: tx-sender})
    (ok true)
  )
)

;; Update plant health
(define-public (update-plant-health (plant-id uint) (healthy bool))
  (let (
    (plant (unwrap! (map-get? plant-registry plant-id) err-not-found))
  )
    (asserts! (is-eq tx-sender (get owner plant)) err-unauthorized)
    
    (map-set plant-registry plant-id (merge plant {healthy: healthy}))
    
    (print {action: "plant-health-updated", plant-id: plant-id, healthy: healthy})
    (ok true)
  )
)

;; Claim milestone
(define-public (claim-milestone (milestone (string-ascii 12)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-none (map-get? gardener-milestones {gardener: tx-sender, milestone: milestone})) err-already-exists)
    
    ;; Check milestone requirements
    (let (
      (milestone-met
        (if (is-eq milestone "caretaker-15") (>= (get care-logs profile) u15)
        (if (is-eq milestone "green-thumb-5") (>= (get plants-owned profile) u5)
        false)))
    )
      (asserts! milestone-met err-unauthorized)
      
      ;; Record milestone
      (map-set gardener-milestones {gardener: tx-sender, milestone: milestone} {
        achievement-date: stacks-block-height,
        plant-count: (get plants-owned profile)
      })
      
      ;; Award milestone tokens
      (try! (mint-tokens tx-sender reward-milestone))
      
      (print {action: "milestone-claimed", gardener: tx-sender, milestone: milestone})
      (ok true)
    )
  )
)

;; Update username
(define-public (update-username (new-username (string-ascii 24)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set gardener-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "username-updated", gardener: tx-sender})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-gardener-profile (gardener principal))
  (map-get? gardener-profiles gardener)
)

(define-read-only (get-plant (plant-id uint))
  (map-get? plant-registry plant-id)
)

(define-read-only (get-care-log (log-id uint))
  (map-get? care-logs log-id)
)

(define-read-only (get-garden-tip (plant-id uint) (tip-giver principal))
  (map-get? garden-tips {plant-id: plant-id, tip-giver: tip-giver})
)

(define-read-only (get-milestone (gardener principal) (milestone (string-ascii 12)))
  (map-get? gardener-milestones {gardener: gardener, milestone: milestone})
)