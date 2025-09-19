;; Supply Chain Authenticity Verification Smart Contract

(define-constant contract-owner tx-sender)

;; System error codes and validation responses
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-ITEM-NOT-FOUND (err u101))
(define-constant ERR-DUPLICATE-REGISTRATION (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-INSUFFICIENT-BALANCE (err u104))
(define-constant ERR-ACTION-FORBIDDEN (err u105))
(define-constant ERR-PRODUCT-INACTIVE (err u106))
(define-constant ERR-CASE-CLOSED (err u107))
(define-constant ERR-INVALID-ADDRESS (err u108))
(define-constant ERR-OWNERSHIP-FAILED (err u109))

;; Authenticity verification thresholds for product analysis
(define-constant low-risk-authenticity-threshold u150)       ;; 50% above normal
(define-constant medium-risk-authenticity-threshold u200)    ;; 100% above normal  
(define-constant high-risk-authenticity-threshold u300)      ;; 200% above normal

;; Penalty structure for different violation severities (microSTX)
(define-constant minor-violation-penalty u1000000)     ;; 1 STX
(define-constant moderate-violation-penalty u5000000)  ;; 5 STX
(define-constant severe-violation-penalty u10000000)   ;; 10 STX

;; System operational limits and boundaries
(define-constant max-description-length u100)
(define-constant min-verification-score u1)
(define-constant max-product-id u999999)
(define-constant max-case-id u999999)

;; GLOBAL STATE VARIABLES

(define-data-var total-tracked-products uint u0)
(define-data-var total-penalty-collected uint u0)
(define-data-var system-treasury-balance uint u0)
(define-data-var next-product-id uint u1)
(define-data-var next-case-id uint u1)

;; DATA STRUCTURES AND STORAGE MAPS

;; Primary product authentication registry
(define-map product-registry
  { product-id: uint }
  {
    manufacturer-address: principal,
    product-description: (string-ascii 100),
    baseline-authenticity-score: uint,
    current-verification-score: uint,
    last-verification-block: uint,
    total-verifications-count: uint,
    is-product-active: bool,
    suspicious-activity-count: uint
  }
)

;; Historical verification data archive
(define-map verification-history
  { product-id: uint, verification-id: uint }
  {
    authenticity-score: uint,
    verified-at-block: uint,
    verification-timestamp: uint,
    deviation-from-baseline: uint
  }
)

;; Counterfeit investigation case database
(define-map investigation-cases
  { case-id: uint }
  {
    target-product-id: uint,
    opened-at-block: uint,
    violation-severity: (string-ascii 10),
    penalty-amount: uint,
    is-resolved: bool,
    resolved-at-block: (optional uint)
  }
)

;; Supply chain auditor access control registry
(define-map authorized-auditors
  { auditor-address: principal }
  { has-audit-access: bool }
)

;; Manufacturer product portfolio tracker
(define-map manufacturer-portfolios
  { manufacturer-address: principal }
  { managed-products-count: uint }
)

;; INPUT VALIDATION AND SECURITY FUNCTIONS

;; Validate principal address format and authenticity
(define-private (is-valid-principal (address principal))
  (not (is-eq address 'SP000000000000000000002Q6VF78))
)

;; Validate product identifier within acceptable range
(define-private (is-valid-product-id (product-id uint))
  (and 
    (> product-id u0)
    (<= product-id max-product-id)
  )
)

;; Validate investigation case identifier
(define-private (is-valid-case-id (case-id uint))
  (and 
    (> case-id u0)
    (<= case-id max-case-id)
  )
)

;; Validate authenticity score parameters
(define-private (is-valid-score (score uint))
  (and 
    (>= score min-verification-score)
    (<= score u999999999)
  )
)

;; Validate product description format
(define-private (is-valid-description (description (string-ascii 100)))
  (and 
    (> (len description) u0)
    (<= (len description) max-description-length)
  )
)

;; ACCESS CONTROL AND AUTHORIZATION

;; Check if caller has administrative privileges
(define-private (has-admin-privileges)
  (is-eq tx-sender contract-owner)
)

;; Verify auditor authorization status
(define-private (has-auditor-access (auditor-address principal))
  (default-to false 
    (get has-audit-access 
      (map-get? authorized-auditors { auditor-address: auditor-address })
    )
  )
)

;; Verify product ownership rights
(define-private (owns-product (product-id uint) (caller principal))
  (match (map-get? product-registry { product-id: product-id })
    product-data (is-eq (get manufacturer-address product-data) caller)
    false
  )
)

;; Check if product exists in registry
(define-private (product-exists (product-id uint))
  (is-some (map-get? product-registry { product-id: product-id }))
)

;; Check if investigation case exists
(define-private (case-exists (case-id uint))
  (is-some (map-get? investigation-cases { case-id: case-id }))
)

;; AUTHENTICITY DETECTION AND RISK ASSESSMENT

;; Calculate authenticity deviation percentage from baseline
(define-private (calculate-authenticity-deviation (baseline uint) (current-score uint))
  (if (is-eq baseline u0)
    u100 ;; Default neutral score for new products
    (/ (* current-score u100) baseline)
  )
)

;; Determine risk severity based on authenticity anomalies
(define-private (assess-risk-level (deviation uint))
  (if (>= deviation high-risk-authenticity-threshold)
    "severe"
    (if (>= deviation medium-risk-authenticity-threshold)
      "moderate"
      (if (>= deviation low-risk-authenticity-threshold)
        "minor"
        "normal"
      )
    )
  )
)

;; Calculate appropriate penalty amount based on risk classification
(define-private (calculate-penalty (risk-level (string-ascii 10)))
  (if (is-eq risk-level "severe")
    severe-violation-penalty
    (if (is-eq risk-level "moderate")
      moderate-violation-penalty
      (if (is-eq risk-level "minor")
        minor-violation-penalty
        u0
      )
    )
  )
)

;; SUPPLY CHAIN AUDITOR MANAGEMENT

;; Grant audit access to new auditor
(define-public (authorize-auditor (auditor-address principal))
  (begin
    (asserts! (has-admin-privileges) ERR-ACCESS-DENIED)
    (asserts! (is-valid-principal auditor-address) ERR-INVALID-ADDRESS)
    (asserts! (not (is-eq auditor-address contract-owner)) ERR-INVALID-INPUT)
    
    (map-set authorized-auditors 
      { auditor-address: auditor-address } 
      { has-audit-access: true }
    )
    (ok true)
  )
)

;; Revoke audit access from auditor
(define-public (revoke-auditor-access (auditor-address principal))
  (begin
    (asserts! (has-admin-privileges) ERR-ACCESS-DENIED)
    (asserts! (is-valid-principal auditor-address) ERR-INVALID-ADDRESS)
    
    (map-set authorized-auditors 
      { auditor-address: auditor-address } 
      { has-audit-access: false }
    )
    (ok true)
  )
)

;; PRODUCT REGISTRATION AND MANAGEMENT

;; Register new product in the supply chain network
(define-public (register-product (manufacturer-address principal) (product-description (string-ascii 100)))
  (let (
    (new-product-id (var-get next-product-id))
    (current-portfolio (default-to { managed-products-count: u0 } 
      (map-get? manufacturer-portfolios { manufacturer-address: manufacturer-address })
    ))
  )
    (asserts! (has-admin-privileges) ERR-ACCESS-DENIED)
    (asserts! (is-valid-principal manufacturer-address) ERR-INVALID-ADDRESS)
    (asserts! (is-valid-description product-description) ERR-INVALID-INPUT)
    
    ;; Create new product registration entry
    (map-set product-registry
      { product-id: new-product-id }
      {
        manufacturer-address: manufacturer-address,
        product-description: product-description,
        baseline-authenticity-score: u0,
        current-verification-score: u0,
        last-verification-block: block-height,
        total-verifications-count: u0,
        is-product-active: true,
        suspicious-activity-count: u0
      }
    )
    
    ;; Update manufacturer portfolio statistics
    (map-set manufacturer-portfolios
      { manufacturer-address: manufacturer-address }
      { managed-products-count: (+ (get managed-products-count current-portfolio) u1) }
    )
    
    ;; Update global system counters
    (var-set next-product-id (+ new-product-id u1))
    (var-set total-tracked-products (+ (var-get total-tracked-products) u1))
    
    (ok new-product-id)
  )
)

;; Deactivate product tracking
(define-public (deactivate-product (product-id uint))
  (let (
    (product-data (unwrap! (map-get? product-registry { product-id: product-id }) ERR-ITEM-NOT-FOUND))
  )
    (asserts! (is-valid-product-id product-id) ERR-INVALID-INPUT)
    (asserts! (or (has-admin-privileges) (owns-product product-id tx-sender)) ERR-ACCESS-DENIED)
    
    (map-set product-registry
      { product-id: product-id }
      (merge product-data { is-product-active: false })
    )
    
    (ok true)
  )
)

;; Reactivate product tracking
(define-public (reactivate-product (product-id uint))
  (let (
    (product-data (unwrap! (map-get? product-registry { product-id: product-id }) ERR-ITEM-NOT-FOUND))
  )
    (asserts! (has-admin-privileges) ERR-ACCESS-DENIED)
    (asserts! (is-valid-product-id product-id) ERR-INVALID-INPUT)
    
    (map-set product-registry
      { product-id: product-id }
      (merge product-data { is-product-active: true })
    )
    
    (ok true)
  )
)

;; AUTHENTICITY VERIFICATION AND COUNTERFEIT DETECTION

;; Process product authenticity verification with fraud analysis
(define-public (verify-product-authenticity (product-id uint) (authenticity-score uint))
  (let (
    (product-data (unwrap! (map-get? product-registry { product-id: product-id }) ERR-ITEM-NOT-FOUND))
    (current-baseline (get baseline-authenticity-score product-data))
    (deviation-percentage (calculate-authenticity-deviation current-baseline authenticity-score))
    (risk-level (assess-risk-level deviation-percentage))
    (updated-verification-count (+ (get total-verifications-count product-data) u1))
  )
    (asserts! (or (has-admin-privileges) (has-auditor-access tx-sender)) ERR-ACCESS-DENIED)
    (asserts! (is-valid-product-id product-id) ERR-INVALID-INPUT)
    (asserts! (is-valid-score authenticity-score) ERR-INVALID-INPUT)
    (asserts! (get is-product-active product-data) ERR-PRODUCT-INACTIVE)
    
    ;; Store verification data in historical archive
    (map-set verification-history
      { product-id: product-id, verification-id: updated-verification-count }
      {
        authenticity-score: authenticity-score,
        verified-at-block: block-height,
        verification-timestamp: block-height,
        deviation-from-baseline: deviation-percentage
      }
    )
    
    ;; Update product registry with latest information
    (map-set product-registry
      { product-id: product-id }
      (merge product-data {
        current-verification-score: authenticity-score,
        last-verification-block: block-height,
        total-verifications-count: updated-verification-count,
        baseline-authenticity-score: (if (is-eq current-baseline u0) authenticity-score current-baseline),
        suspicious-activity-count: (if (not (is-eq risk-level "normal"))
                                    (+ (get suspicious-activity-count product-data) u1)
                                    (get suspicious-activity-count product-data))
      })
    )
    
    ;; Trigger investigation for suspicious patterns
    (if (not (is-eq risk-level "normal"))
      (let (
        (new-case-id (var-get next-case-id))
        (penalty-amount (calculate-penalty risk-level))
      )
        (map-set investigation-cases
          { case-id: new-case-id }
          {
            target-product-id: product-id,
            opened-at-block: block-height,
            violation-severity: risk-level,
            penalty-amount: penalty-amount,
            is-resolved: false,
            resolved-at-block: none
          }
        )
        (var-set next-case-id (+ new-case-id u1))
        (var-set total-penalty-collected (+ (var-get total-penalty-collected) penalty-amount))
        (ok { 
          verification-successful: true, 
          anomaly-detected: true, 
          case-id: new-case-id, 
          risk-level: risk-level 
        })
      )
      (ok { 
        verification-successful: true, 
        anomaly-detected: false, 
        case-id: u0, 
        risk-level: "normal" 
      })
    )
  )
)

;; COUNTERFEIT CASE RESOLUTION AND PENALTY COLLECTION

;; Resolve investigation case and collect penalty
(define-public (resolve-investigation (case-id uint))
  (let (
    (case-data (unwrap! (map-get? investigation-cases { case-id: case-id }) ERR-ITEM-NOT-FOUND))
    (penalty-amount (get penalty-amount case-data))
  )
    (asserts! (is-valid-case-id case-id) ERR-INVALID-INPUT)
    (asserts! (not (get is-resolved case-data)) ERR-CASE-CLOSED)
    
    ;; Execute penalty payment transfer
    (try! (stx-transfer? penalty-amount tx-sender (as-contract tx-sender)))
    
    ;; Mark investigation case as resolved
    (map-set investigation-cases
      { case-id: case-id }
      (merge case-data {
        is-resolved: true,
        resolved-at-block: (some block-height)
      })
    )
    
    ;; Update system treasury balance
    (var-set system-treasury-balance (+ (var-get system-treasury-balance) penalty-amount))
    
    (ok true)
  )
)

;; TREASURY AND FINANCIAL MANAGEMENT

;; Withdraw funds from system treasury
(define-public (withdraw-funds (amount uint))
  (begin
    (asserts! (has-admin-privileges) ERR-ACCESS-DENIED)
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (asserts! (<= amount (var-get system-treasury-balance)) ERR-INSUFFICIENT-BALANCE)
    
    (try! (as-contract (stx-transfer? amount tx-sender contract-owner)))
    (var-set system-treasury-balance (- (var-get system-treasury-balance) amount))
    
    (ok true)
  )
)

;; PUBLIC DATA QUERY INTERFACE

;; Get complete product registration information
(define-read-only (get-product-info (product-id uint))
  (if (is-valid-product-id product-id)
    (map-get? product-registry { product-id: product-id })
    none
  )
)

;; Get historical verification data entry
(define-read-only (get-verification-record (product-id uint) (verification-id uint))
  (if (and (is-valid-product-id product-id) (> verification-id u0))
    (map-get? verification-history { product-id: product-id, verification-id: verification-id })
    none
  )
)

;; Get investigation case information
(define-read-only (get-case-info (case-id uint))
  (if (is-valid-case-id case-id)
    (map-get? investigation-cases { case-id: case-id })
    none
  )
)

;; Get comprehensive system statistics
(define-read-only (get-system-stats)
  {
    total-products: (var-get total-tracked-products),
    total-penalties: (var-get total-penalty-collected),
    treasury-balance: (var-get system-treasury-balance),
    next-product-id: (var-get next-product-id),
    next-case-id: (var-get next-case-id)
  }
)

;; Check auditor authorization status
(define-read-only (check-auditor-status (auditor-address principal))
  (if (is-valid-principal auditor-address)
    (has-auditor-access auditor-address)
    false
  )
)

;; Get manufacturer product count
(define-read-only (get-manufacturer-product-count (manufacturer-address principal))
  (if (is-valid-principal manufacturer-address)
    (default-to u0 (get managed-products-count (map-get? manufacturer-portfolios { manufacturer-address: manufacturer-address })))
    u0
  )
)

;; Calculate current product authenticity deviation
(define-read-only (get-authenticity-deviation (product-id uint))
  (if (is-valid-product-id product-id)
    (match (map-get? product-registry { product-id: product-id })
      product-data (calculate-authenticity-deviation 
                    (get baseline-authenticity-score product-data) 
                    (get current-verification-score product-data))
      u0
    )
    u0
  )
)

;; Verify product ownership credentials
(define-read-only (verify-ownership (product-id uint) (claimed-owner principal))
  (if (and (is-valid-product-id product-id) (is-valid-principal claimed-owner))
    (owns-product product-id claimed-owner)
    false
  )
)