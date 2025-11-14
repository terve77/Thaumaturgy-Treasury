;; GrimoireVault: Decentralized Ancient Spell Exchange Smart Contract
;; A secure blockchain-based marketplace enabling wizards to trade mystical spell knowledge
;; with built-in escrow protection, reputation tracking, dispute resolution, and automated settlements

;; Contract error codes for validation and security
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-RESOURCE-ALREADY-EXISTS (err u101))
(define-constant ERR-RESOURCE-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT-SPECIFIED (err u104))
(define-constant ERR-ITEM-ALREADY-SOLD (err u105))
(define-constant ERR-CANNOT-PURCHASE-OWN-LISTING (err u106))
(define-constant ERR-INVALID-TIME-DURATION (err u107))
(define-constant ERR-INVALID-PRICE-AMOUNT (err u108))
(define-constant ERR-REVIEW-ALREADY-EXISTS (err u109))
(define-constant ERR-CANNOT-REVIEW-OWN-ITEM (err u110))
(define-constant ERR-INVALID-RATING-VALUE (err u111))
(define-constant ERR-DISPUTE-ALREADY-CREATED (err u112))
(define-constant ERR-DISPUTE-NOT-FOUND (err u113))
(define-constant ERR-DISPUTE-ALREADY-RESOLVED (err u114))
(define-constant ERR-ESCROW-TIME-EXPIRED (err u115))
(define-constant ERR-ESCROW-STILL-ACTIVE (err u116))

;; Core platform configuration settings
(define-constant archmage-council tx-sender)
(define-constant tribute-percentage u200)  ;; 2% represented as 200 basis points
(define-constant percentage-denominator u10000)
(define-constant magical-binding-period u604800)  ;; One week in seconds for apprentice protection

;; Ancient spell types available in the grimoire vault
(define-constant transmutation-incantation u1)    ;; Ability to transform matter
(define-constant divination-ritual u2)            ;; Ability to see future events  
(define-constant necromancy-curse u3)             ;; Ability to manipulate death
(define-constant celestial-blessing u4)           ;; Ability to channel divine power

;; Dispute resolution outcome options
(define-constant conflict-awaiting-judgment u1)
(define-constant conflict-apprentice-prevails u2)
(define-constant conflict-wizard-prevails u3)
(define-constant conflict-balanced-resolution u4)

;; Primary grimoire spell listings storage
(define-map grimoire-spell-offerings
  { offering-index: uint }
  {
    spell-merchant: principal,
    incantation-class: uint,
    spell-potency-duration: uint,
    tome-cost-ustx: uint,
    incantation-inscription: (string-ascii 256),
    spell-obtainable: bool,
    inscription-epoch: uint
  }
)

;; Wizard coin purse balances maintained by contract
(define-map wizard-coin-reserves
  { mage-identity: principal }
  { reserve-ustx: uint }
)

;; Record of learned spells per wizard
(define-map mastered-incantations
  { spell-keeper: principal, spell-scroll-id: uint }
  {
    incantation-class: uint,
    spell-potency-duration: uint,
    learning-epoch: uint,
    spell-fade-epoch: uint,
    incantation-invoked: bool,
    originating-tome-index: uint,
    merchant-received-payment: bool
  }
)

;; Wizard reputation and spell transaction history tracking
(define-map arcane-practitioner-prestige
  { practitioner-identity: principal }
  {
    tomes-successfully-sold: uint,
    spells-successfully-learned: uint,
    accumulated-praise-points: uint,
    testimonials-received: uint,
    prestige-mean-value: uint
  }
)

;; Wizard-generated testimonials and ratings system
(define-map spell-exchange-testimonials
  { testimonial-scribe: principal, testimonial-tome-index: uint }
  {
    praise-magnitude: uint,
    testimonial-inscription: (string-ascii 500),
    testimonial-epoch: uint,
    merchant-acknowledged: principal
  }
)

;; Escrow system for secure spell transactions
(define-map mystical-binding-reserves
  { apprentice-identity: principal, bound-scroll-id: uint }
  {
    bound-tribute: uint,
    recipient-merchant: principal,
    binding-release-epoch: uint,
    tribute-transferred: bool
  }
)

;; Dispute management and resolution tracking
(define-map arcane-conflict-dossiers
  { conflict-docket-number: uint }
  {
    aggrieved-apprentice: principal,
    challenged-merchant: principal,
    contested-scroll-id: uint,
    conflict-testimony: (string-ascii 1000),
    adjudication-status: uint,
    conflict-initiation-epoch: uint,
    conflict-conclusion-epoch: (optional uint),
    council-judgment-scrolls: (optional (string-ascii 1000))
  }
)

;; Global grimoire vault state variables
(define-data-var next-offering-index-sequence uint u1)
(define-data-var next-scroll-identity-sequence uint u1)
(define-data-var next-conflict-docket-sequence uint u1)
(define-data-var available-spell-offerings uint u0)
(define-data-var concluded-spell-exchanges uint u0)
(define-data-var vault-tribute-accumulation uint u0)
(define-data-var initiated-conflicts-tally uint u0)

;; Utility functions for common mystical operations
(define-read-only (determine-lesser-magnitude (magnitude-alpha uint) (magnitude-beta uint))
  (if (< magnitude-alpha magnitude-beta) magnitude-alpha magnitude-beta)
)

(define-read-only (retrieve-spell-offering (offering-index uint))
  (map-get? grimoire-spell-offerings { offering-index: offering-index })
)

(define-read-only (inspect-coin-reserve (mage-identity principal))
  (default-to u0 (get reserve-ustx (map-get? wizard-coin-reserves { mage-identity: mage-identity })))
)

(define-read-only (retrieve-mastered-spell (keeper-principal principal) (scroll-id uint))
  (map-get? mastered-incantations { spell-keeper: keeper-principal, spell-scroll-id: scroll-id })
)

(define-read-only (inspect-practitioner-prestige (practitioner-identity principal))
  (default-to 
    { tomes-successfully-sold: u0, spells-successfully-learned: u0, accumulated-praise-points: u0, testimonials-received: u0, prestige-mean-value: u0 }
    (map-get? arcane-practitioner-prestige { practitioner-identity: practitioner-identity }))
)

(define-read-only (retrieve-testimonial-record (scribe-principal principal) (tome-index uint))
  (map-get? spell-exchange-testimonials { testimonial-scribe: scribe-principal, testimonial-tome-index: tome-index })
)

(define-read-only (inspect-binding-reserve (apprentice-principal principal) (scroll-id uint))
  (map-get? mystical-binding-reserves { apprentice-identity: apprentice-principal, bound-scroll-id: scroll-id })
)

(define-read-only (retrieve-conflict-dossier (docket-number uint))
  (map-get? arcane-conflict-dossiers { conflict-docket-number: docket-number })
)

(define-read-only (get-vault-metrics)
  {
    available-incantations: (var-get available-spell-offerings),
    finalized-exchanges: (var-get concluded-spell-exchanges),
    vault-treasury: (var-get vault-tribute-accumulation),
    subsequent-offering-index: (var-get next-offering-index-sequence),
    documented-conflicts: (var-get initiated-conflicts-tally)
  }
)

(define-read-only (compute-tribute-allocation (transaction-value uint))
  (/ (* transaction-value tribute-percentage) percentage-denominator)
)

(define-read-only (authenticate-incantation-class (spell-classification uint))
  (or (is-eq spell-classification transmutation-incantation)
      (or (is-eq spell-classification divination-ritual)
          (or (is-eq spell-classification necromancy-curse)
              (is-eq spell-classification celestial-blessing))))
)

(define-read-only (calculate-amplified-prestige (practitioner-identity principal))
  (let ((prestige-metrics (inspect-practitioner-prestige practitioner-identity)))
    (if (is-eq (get testimonials-received prestige-metrics) u0)
        u0
        (let ((foundational-prestige (get prestige-mean-value prestige-metrics))
              (merchant-amplification (determine-lesser-magnitude (/ (get tomes-successfully-sold prestige-metrics) u10) u5))
              (scholar-amplification (determine-lesser-magnitude (/ (get spells-successfully-learned prestige-metrics) u20) u3)))
          (+ foundational-prestige merchant-amplification scholar-amplification))))
)

(define-read-only (verify-master-wizard-status (merchant-principal principal))
  (let ((amplified-prestige (calculate-amplified-prestige merchant-principal))
        (merchant-metrics (inspect-practitioner-prestige merchant-principal)))
    (and (>= amplified-prestige u35) (>= (get tomes-successfully-sold merchant-metrics) u5)))
)

(define-read-only (get-incantation-designation (spell-classification uint))
  (if (is-eq spell-classification transmutation-incantation)
      "Alchemical Transformation Spell"
      (if (is-eq spell-classification divination-ritual)
          "Prophetic Vision Ritual"
          (if (is-eq spell-classification necromancy-curse)
              "Death's Embrace Hex"
              (if (is-eq spell-classification celestial-blessing)
                  "Divine Light Invocation"
                  "Unclassified Incantation"))))
)

;; Internal helper functions for mystical state management
(define-private (adjust-coin-reserve (mage-principal principal) (updated-reserve uint))
  (map-set wizard-coin-reserves { mage-identity: mage-principal } { reserve-ustx: updated-reserve })
)

(define-private (advance-offering-sequence)
  (let ((current-sequence (var-get next-offering-index-sequence)))
    (var-set next-offering-index-sequence (+ current-sequence u1))
    current-sequence)
)

(define-private (advance-scroll-sequence)
  (let ((current-sequence (var-get next-scroll-identity-sequence)))
    (var-set next-scroll-identity-sequence (+ current-sequence u1))
    current-sequence)
)

(define-private (advance-conflict-sequence)
  (let ((current-sequence (var-get next-conflict-docket-sequence)))
    (var-set next-conflict-docket-sequence (+ current-sequence u1))
    current-sequence)
)

(define-private (augment-merchant-chronicle (merchant-principal principal))
  (let ((current-metrics (inspect-practitioner-prestige merchant-principal)))
    (map-set arcane-practitioner-prestige 
      { practitioner-identity: merchant-principal }
      (merge current-metrics { tomes-successfully-sold: (+ (get tomes-successfully-sold current-metrics) u1) }))
    true)
)

(define-private (augment-scholar-chronicle (apprentice-principal principal))
  (let ((current-metrics (inspect-practitioner-prestige apprentice-principal)))
    (map-set arcane-practitioner-prestige 
      { practitioner-identity: apprentice-principal }
      (merge current-metrics { spells-successfully-learned: (+ (get spells-successfully-learned current-metrics) u1) }))
    true)
)

;; Main grimoire vault functionality implementation
(define-public (inscribe-spell-offering (spell-classification uint) (potency-duration uint) (tome-price uint) (spell-inscription (string-ascii 256)))
  (let ((new-offering-index (advance-offering-sequence))
        (current-epoch block-height))
    (asserts! (authenticate-incantation-class spell-classification) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (> potency-duration u0) ERR-INVALID-TIME-DURATION)
    (asserts! (> tome-price u0) ERR-INVALID-PRICE-AMOUNT)
    (asserts! (<= (len spell-inscription) u256) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (map-set grimoire-spell-offerings 
      { offering-index: new-offering-index }
      {
        spell-merchant: tx-sender,
        incantation-class: spell-classification,
        spell-potency-duration: potency-duration,
        tome-cost-ustx: tome-price,
        incantation-inscription: spell-inscription,
        spell-obtainable: true,
        inscription-epoch: current-epoch
      }
    )
    
    (var-set available-spell-offerings (+ (var-get available-spell-offerings) u1))
    (ok new-offering-index)
  )
)

;; Complete spell acquisition with mystical binding protection
(define-public (learn-spell-with-binding (offering-index uint))
  (let ((offering-details (unwrap! (retrieve-spell-offering offering-index) ERR-RESOURCE-NOT-FOUND))
        (apprentice-reserves (inspect-coin-reserve tx-sender))
        (complete-cost (get tome-cost-ustx offering-details))
        (tribute-portion (compute-tribute-allocation complete-cost))
        (merchant-portion (- complete-cost tribute-portion))
        (merchant-principal (get spell-merchant offering-details))
        (new-scroll-id (advance-scroll-sequence))
        (current-epoch block-height)
        (binding-expiry (+ current-epoch magical-binding-period)))
    
    ;; Validate learning eligibility and requirements
    (asserts! (get spell-obtainable offering-details) ERR-ITEM-ALREADY-SOLD)
    (asserts! (not (is-eq tx-sender merchant-principal)) ERR-CANNOT-PURCHASE-OWN-LISTING)
    (asserts! (>= apprentice-reserves complete-cost) ERR-INSUFFICIENT-BALANCE)
    
    ;; Transfer tribute into contract binding
    (try! (stx-transfer? complete-cost tx-sender (as-contract tx-sender)))
    
    ;; Update apprentice's internal reserve
    (adjust-coin-reserve tx-sender (- apprentice-reserves complete-cost))
    
    ;; Establish mystical binding protection for exchange
    (map-set mystical-binding-reserves
      { apprentice-identity: tx-sender, bound-scroll-id: new-scroll-id }
      {
        bound-tribute: merchant-portion,
        recipient-merchant: merchant-principal,
        binding-release-epoch: binding-expiry,
        tribute-transferred: false
      }
    )
    
    ;; Collect vault tribute immediately
    (var-set vault-tribute-accumulation (+ (var-get vault-tribute-accumulation) tribute-portion))
    
    ;; Mark original offering as no longer obtainable
    (map-set grimoire-spell-offerings
      { offering-index: offering-index }
      (merge offering-details { spell-obtainable: false })
    )
    
    ;; Create mastered spell record for apprentice
    (map-set mastered-incantations
      { spell-keeper: tx-sender, spell-scroll-id: new-scroll-id }
      {
        incantation-class: (get incantation-class offering-details),
        spell-potency-duration: (get spell-potency-duration offering-details),
        learning-epoch: current-epoch,
        spell-fade-epoch: (+ current-epoch (get spell-potency-duration offering-details)),
        incantation-invoked: false,
        originating-tome-index: offering-index,
        merchant-received-payment: false
      }
    )
    
    ;; Update prestige chronicles for both parties
    (augment-merchant-chronicle merchant-principal)
    (augment-scholar-chronicle tx-sender)
    
    ;; Update overall vault statistics
    (var-set concluded-spell-exchanges (+ (var-get concluded-spell-exchanges) u1))
    
    (ok new-scroll-id)
  )
)

;; Release bound tribute to merchant after successful spell transfer
(define-public (release-mystical-binding (apprentice-principal principal) (scroll-identity uint))
  (let ((binding-details (unwrap! (inspect-binding-reserve apprentice-principal scroll-identity) ERR-RESOURCE-NOT-FOUND))
        (spell-chronicle (unwrap! (retrieve-mastered-spell apprentice-principal scroll-identity) ERR-RESOURCE-NOT-FOUND))
        (current-epoch block-height))
    
    ;; Verify authorization: apprentice can manually release or automatic after binding period
    (asserts! (or (is-eq tx-sender apprentice-principal) 
                  (>= current-epoch (get binding-release-epoch binding-details))) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (not (get tribute-transferred binding-details)) ERR-ITEM-ALREADY-SOLD)
    
    ;; Execute tribute transfer to merchant
    (try! (as-contract (stx-transfer? (get bound-tribute binding-details) tx-sender (get recipient-merchant binding-details))))
    
    ;; Update binding status to transferred
    (map-set mystical-binding-reserves
      { apprentice-identity: apprentice-principal, bound-scroll-id: scroll-identity }
      (merge binding-details { tribute-transferred: true })
    )
    
    ;; Update mastered spell record with payment status
    (map-set mastered-incantations
      { spell-keeper: apprentice-principal, spell-scroll-id: scroll-identity }
      (merge spell-chronicle { merchant-received-payment: true })
    )
    
    (ok true)
  )
)

;; Invoke mastered spell for manifestation
(define-public (invoke-mastered-incantation (scroll-identity uint))
  (let ((spell-knowledge (unwrap! (retrieve-mastered-spell tx-sender scroll-identity) ERR-RESOURCE-NOT-FOUND))
        (current-epoch block-height))
    
    (asserts! (not (get incantation-invoked spell-knowledge)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= current-epoch (get spell-fade-epoch spell-knowledge)) ERR-UNAUTHORIZED-ACCESS)
    
    ;; Mark incantation as invoked
    (map-set mastered-incantations
      { spell-keeper: tx-sender, spell-scroll-id: scroll-identity }
      (merge spell-knowledge { incantation-invoked: true })
    )
    (ok {
      manifested-spell-class: (get incantation-class spell-knowledge),
      manifestation-duration: (get spell-potency-duration spell-knowledge),
      invocation-confirmation: "Incantation successfully invoked and mystical energies unleashed!"
    })
  )
)

;; Remove spell offering from grimoire vault (merchant only)
(define-public (withdraw-spell-offering (offering-index uint))
  (let ((offering-chronicle (unwrap! (retrieve-spell-offering offering-index) ERR-RESOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get spell-merchant offering-chronicle)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (get spell-obtainable offering-chronicle) ERR-ITEM-ALREADY-SOLD)
    
    (map-set grimoire-spell-offerings
      { offering-index: offering-index }
      (merge offering-chronicle { spell-obtainable: false })
    )
    
    (ok true)
  )
)

;; Create conflict dossier for problematic spell exchanges
(define-public (lodge-arcane-conflict (scroll-identity uint) (conflict-testimony (string-ascii 1000)))
  (let ((spell-chronicle (unwrap! (retrieve-mastered-spell tx-sender scroll-identity) ERR-RESOURCE-NOT-FOUND))
        (binding-chronicle (unwrap! (inspect-binding-reserve tx-sender scroll-identity) ERR-RESOURCE-NOT-FOUND))
        (new-docket-number (advance-conflict-sequence))
        (current-epoch block-height))
    
    ;; Ensure conflict is lodged within binding protection period
    (asserts! (< current-epoch (get binding-release-epoch binding-chronicle)) ERR-ESCROW-TIME-EXPIRED)
    (asserts! (not (get tribute-transferred binding-chronicle)) ERR-ITEM-ALREADY-SOLD)
    (asserts! (<= (len conflict-testimony) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Create new conflict dossier record
    (map-set arcane-conflict-dossiers
      { conflict-docket-number: new-docket-number }
      {
        aggrieved-apprentice: tx-sender,
        challenged-merchant: (get recipient-merchant binding-chronicle),
        contested-scroll-id: scroll-identity,
        conflict-testimony: conflict-testimony,
        adjudication-status: conflict-awaiting-judgment,
        conflict-initiation-epoch: current-epoch,
        conflict-conclusion-epoch: none,
        council-judgment-scrolls: none
      }
    )
    
    (var-set initiated-conflicts-tally (+ (var-get initiated-conflicts-tally) u1))
    (ok new-docket-number)
  )
)

;; Administrative function to adjudicate conflict dossiers
(define-public (render-council-judgment (docket-number uint) (judgment-outcome uint) (judgment-scrolls (string-ascii 1000)))
  (let ((dossier-chronicle (unwrap! (retrieve-conflict-dossier docket-number) ERR-RESOURCE-NOT-FOUND))
        (binding-chronicle (unwrap! (inspect-binding-reserve (get aggrieved-apprentice dossier-chronicle) (get contested-scroll-id dossier-chronicle)) ERR-RESOURCE-NOT-FOUND))
        (current-epoch block-height))
    
    (asserts! (is-eq tx-sender archmage-council) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-eq (get adjudication-status dossier-chronicle) conflict-awaiting-judgment) ERR-DISPUTE-ALREADY-RESOLVED)
    (asserts! (<= (len judgment-scrolls) u1000) ERR-INVALID-AMOUNT-SPECIFIED)
    
    ;; Update conflict dossier with judgment details
    (map-set arcane-conflict-dossiers
      { conflict-docket-number: docket-number }
      (merge dossier-chronicle {
        adjudication-status: judgment-outcome,
        conflict-conclusion-epoch: (some current-epoch),
        council-judgment-scrolls: (some judgment-scrolls)
      })
    )
    
    ;; Distribute bound tribute based on judgment outcome
    (if (is-eq judgment-outcome conflict-apprentice-prevails)
        ;; Refund complete tribute to apprentice
        (try! (as-contract (stx-transfer? (get bound-tribute binding-chronicle) tx-sender (get aggrieved-apprentice dossier-chronicle))))
        (if (is-eq judgment-outcome conflict-wizard-prevails)
            ;; Release complete tribute to merchant
            (try! (as-contract (stx-transfer? (get bound-tribute binding-chronicle) tx-sender (get challenged-merchant dossier-chronicle))))
            ;; Divide tribute equally between parties
            (let ((divided-tribute (/ (get bound-tribute binding-chronicle) u2)))
              (try! (as-contract (stx-transfer? divided-tribute tx-sender (get aggrieved-apprentice dossier-chronicle))))
              (try! (as-contract (stx-transfer? divided-tribute tx-sender (get challenged-merchant dossier-chronicle)))))))
    
    ;; Mark binding as completely adjudicated
    (map-set mystical-binding-reserves
      { apprentice-identity: (get aggrieved-apprentice dossier-chronicle), bound-scroll-id: (get contested-scroll-id dossier-chronicle) }
      (merge binding-chronicle { tribute-transferred: true })
    )
    
    (ok true)
  )
)

;; Add coins to wizard's internal vault reserve
(define-public (deposit-to-coin-reserve (deposit-magnitude uint))
  (begin
    (asserts! (> deposit-magnitude u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (try! (stx-transfer? deposit-magnitude tx-sender (as-contract tx-sender)))
    (adjust-coin-reserve tx-sender (+ (inspect-coin-reserve tx-sender) deposit-magnitude))
    (ok true)
  )
)

;; Withdraw coins from wizard's internal vault reserve
(define-public (extract-from-coin-reserve (extraction-magnitude uint))
  (let ((accessible-reserve (inspect-coin-reserve tx-sender)))
    (asserts! (> extraction-magnitude u0) ERR-INVALID-AMOUNT-SPECIFIED)
    (asserts! (<= extraction-magnitude accessible-reserve) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? extraction-magnitude tx-sender tx-sender)))
    (adjust-coin-reserve tx-sender (- accessible-reserve extraction-magnitude))
    (ok true)
  )
)

;; Council function to claim accumulated tribute
(define-public (claim-vault-treasury)
  (let ((accumulated-tribute (var-get vault-tribute-accumulation)))
    (asserts! (is-eq tx-sender archmage-council) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (> accumulated-tribute u0) ERR-INVALID-AMOUNT-SPECIFIED)
    
    (try! (as-contract (stx-transfer? accumulated-tribute tx-sender archmage-council)))
    (var-set vault-tribute-accumulation u0)
    (ok accumulated-tribute)
  )
)

;; Query obtainable spell offerings with pagination support
(define-read-only (peruse-grimoire-offerings (page-offset uint) (entries-per-page uint))
  (let ((maximum-offering-index (var-get next-offering-index-sequence)))
    (list))
)

;; Check if specific offering is currently obtainable
(define-private (confirm-offering-accessibility (offering-index uint))
  (match (retrieve-spell-offering offering-index)
    offering-chronicle (get spell-obtainable offering-chronicle)
    false)
)

;; Retrieve wizard's compendium of mastered spells
(define-read-only (get-spell-compendium (wizard-principal principal))
  (let ((spell-compendium (list)))
    spell-compendium)
  )

;; Initialize grimoire vault contract settings
(define-public (establish-archmage-council)
  (begin
    (asserts! (is-eq tx-sender archmage-council) ERR-UNAUTHORIZED-ACCESS)
    (ok true)
  )
)