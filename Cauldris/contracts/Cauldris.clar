;; Cauldris - Magical Potion Brewing Guild Smart Contract
;; Theme: Magical potion brewing with alchemist apprenticeships and patronage system

;; Define error constants
(define-constant ERR-NOT-MASTER-ALCHEMIST (err u100))
(define-constant ERR-RECIPE-ALREADY-SPONSORED (err u101))
(define-constant ERR-INSUFFICIENT-MYSTICAL-ESSENCE (err u102))
(define-constant ERR-BREW-NOT-BUBBLING (err u103))
(define-constant ERR-POTION-NOT-READY (err u104))

;; Define data maps
(define-map cauldris-recipes 
  { recipe-id: uint }
  {
    master-alchemist: principal,
    essence-patron: (optional principal),
    ingredient-cost: uint,
    wisdom-fee: uint,
    brewing-moons: uint,
    cauldron-ignition: (optional uint),
    brewing-status: (string-ascii 20)
  }
)

(define-map mystical-vaults principal uint)

;; Public functions

;; Submit a new potion recipe to the Cauldris guild
(define-public (submit-recipe (ingredient-cost uint) (wisdom-fee uint) (brewing-moons uint))
  (let ((recipe-id (+ (var-get cauldris-codex) u1)))
    (map-set cauldris-recipes 
      { recipe-id: recipe-id }
      {
        master-alchemist: tx-sender,
        essence-patron: none,
        ingredient-cost: ingredient-cost,
        wisdom-fee: wisdom-fee,
        brewing-moons: brewing-moons,
        cauldron-ignition: none,
        brewing-status: "AWAITING_PATRON"
      }
    )
    (var-set cauldris-codex recipe-id)
    (ok recipe-id)
  )
)

;; Sponsor a recipe's brewing process
(define-public (sponsor-brewing (recipe-id uint))
  (let (
    (recipe (unwrap! (map-get? cauldris-recipes { recipe-id: recipe-id }) ERR-BREW-NOT-BUBBLING))
    (patron-essence (default-to u0 (map-get? mystical-vaults tx-sender)))
  )
    (asserts! (is-none (get essence-patron recipe)) ERR-RECIPE-ALREADY-SPONSORED)
    (asserts! (>= patron-essence (get ingredient-cost recipe)) ERR-INSUFFICIENT-MYSTICAL-ESSENCE)
    
    (map-set cauldris-recipes { recipe-id: recipe-id }
      (merge recipe { 
        essence-patron: (some tx-sender),
        cauldron-ignition: (some stacks-block-height),
        brewing-status: "BUBBLING"
      })
    )
    (map-set mystical-vaults tx-sender (- patron-essence (get ingredient-cost recipe)))
    (map-set mystical-vaults (get master-alchemist recipe) (+ (default-to u0 (map-get? mystical-vaults (get master-alchemist recipe))) (get ingredient-cost recipe)))
    (ok true)
  )
)

;; Complete the brewing process and claim rewards
(define-public (complete-brewing (recipe-id uint))
  (let (
    (recipe (unwrap! (map-get? cauldris-recipes { recipe-id: recipe-id }) ERR-BREW-NOT-BUBBLING))
    (alchemist-essence (default-to u0 (map-get? mystical-vaults tx-sender)))
    (wisdom-payment (+ (get ingredient-cost recipe) (/ (* (get ingredient-cost recipe) (get wisdom-fee recipe)) u100)))
  )
    (asserts! (is-eq (get master-alchemist recipe) tx-sender) ERR-NOT-MASTER-ALCHEMIST)
    (asserts! (is-eq (get brewing-status recipe) "BUBBLING") ERR-BREW-NOT-BUBBLING)
    (asserts! (>= (- stacks-block-height (unwrap! (get cauldron-ignition recipe) ERR-BREW-NOT-BUBBLING)) (get brewing-moons recipe)) ERR-POTION-NOT-READY)
    (asserts! (>= alchemist-essence wisdom-payment) ERR-INSUFFICIENT-MYSTICAL-ESSENCE)
    
    (map-set mystical-vaults tx-sender (- alchemist-essence wisdom-payment))
    (map-set mystical-vaults (unwrap! (get essence-patron recipe) ERR-BREW-NOT-BUBBLING) (+ (default-to u0 (map-get? mystical-vaults (unwrap! (get essence-patron recipe) ERR-BREW-NOT-BUBBLING))) wisdom-payment))
    (map-set cauldris-recipes { recipe-id: recipe-id } (merge recipe { brewing-status: "MASTERED" }))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-recipe-details (recipe-id uint))
  (map-get? cauldris-recipes { recipe-id: recipe-id })
)

(define-read-only (get-essence-balance (alchemist principal))
  (default-to u0 (map-get? mystical-vaults alchemist))
)

(define-read-only (get-total-recipes)
  (var-get cauldris-codex)
)

;; Initialize the Cauldris recipe codex
(define-data-var cauldris-codex uint u0)