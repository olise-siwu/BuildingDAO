;; title: BuildingDAO
;; version: 1.0.0
;; summary: Multi-tenant governance framework for residential complex coordination
;; description: A decentralized governance system for managing residential buildings,
;;              including tenant registration, proposal voting, fee management, and maintenance coordination

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-tenant (err u101))
(define-constant err-already-tenant (err u102))
(define-constant err-unit-occupied (err u103))
(define-constant err-invalid-proposal (err u104))
(define-constant err-already-voted (err u105))
(define-constant err-proposal-expired (err u106))
(define-constant err-proposal-active (err u107))
(define-constant err-insufficient-votes (err u108))
(define-constant err-invalid-unit (err u109))
(define-constant err-insufficient-balance (err u110))

;; Data Variables
(define-data-var proposal-count uint u0)
(define-data-var total-units uint u0)
(define-data-var voting-period uint u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-data-var quorum-percentage uint u50) ;; 50% quorum required
(define-data-var approval-threshold uint u66) ;; 66% approval needed
(define-data-var maintenance-fee-per-unit uint u1000000) ;; 1 STX per unit (in microSTX)

;; Data Maps

;; Tenant registry - maps principal to tenant info
(define-map tenants
    principal
    {
        unit-number: uint,
        joined-at: uint,
        is-active: bool,
        fees-paid: uint
    }
)

;; Unit registry - tracks which units exist and are occupied
(define-map units
    uint
    {
        owner: principal,
        is-occupied: bool,
        square-footage: uint
    }
)

;; Proposals for governance decisions
(define-map proposals
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        proposal-type: (string-ascii 50),
        created-at: uint,
        end-block: uint,
        yes-votes: uint,
        no-votes: uint,
        executed: bool,
        approved: bool
    }
)

;; Track votes per proposal per tenant
(define-map proposal-votes
    {proposal-id: uint, voter: principal}
    {vote: bool, weight: uint}
)

;; Maintenance fund contributions
(define-map maintenance-contributions
    principal
    uint
)

;; Public Functions

;; Register a new unit in the building
(define-public (register-unit (unit-number uint) (square-footage uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? units unit-number)) err-unit-occupied)
        (map-set units unit-number {
            owner: contract-owner,
            is-occupied: false,
            square-footage: square-footage
        })
        (var-set total-units (+ (var-get total-units) u1))
        (ok unit-number)
    )
)

;; Add a tenant to a specific unit
(define-public (add-tenant (tenant principal) (unit-number uint))
    (let
        (
            (unit-info (unwrap! (map-get? units unit-number) err-invalid-unit))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? tenants tenant)) err-already-tenant)
        (asserts! (is-eq (get is-occupied unit-info) false) err-unit-occupied)

        ;; Update tenant record
        (map-set tenants tenant {
            unit-number: unit-number,
            joined-at: stacks-block-height,
            is-active: true,
            fees-paid: u0
        })

        ;; Update unit as occupied
        (map-set units unit-number (merge unit-info {
            owner: tenant,
            is-occupied: true
        }))

        (ok true)
    )
)

;; Remove a tenant from the building
(define-public (remove-tenant (tenant principal))
    (let
        (
            (tenant-info (unwrap! (map-get? tenants tenant) err-not-tenant))
            (unit-info (unwrap! (map-get? units (get unit-number tenant-info)) err-invalid-unit))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Mark tenant as inactive
        (map-set tenants tenant (merge tenant-info {is-active: false}))

        ;; Free up the unit
        (map-set units (get unit-number tenant-info) (merge unit-info {
            owner: contract-owner,
            is-occupied: false
        }))

        (ok true)
    )
)

;; Create a governance proposal
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (proposal-type (string-ascii 50)))
    (let
        (
            (proposal-id (+ (var-get proposal-count) u1))
            (tenant-info (unwrap! (map-get? tenants tx-sender) err-not-tenant))
        )
        (asserts! (get is-active tenant-info) err-not-tenant)

        (map-set proposals proposal-id {
            proposer: tx-sender,
            title: title,
            description: description,
            proposal-type: proposal-type,
            created-at: stacks-block-height,
            end-block: (+ stacks-block-height (var-get voting-period)),
            yes-votes: u0,
            no-votes: u0,
            executed: false,
            approved: false
        })

        (var-set proposal-count proposal-id)
        (ok proposal-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (tenant-info (unwrap! (map-get? tenants tx-sender) err-not-tenant))
            (vote-key {proposal-id: proposal-id, voter: tx-sender})
            (vote-weight u1) ;; Each tenant gets 1 vote (could be adjusted based on unit size)
        )
        (asserts! (get is-active tenant-info) err-not-tenant)
        (asserts! (is-none (map-get? proposal-votes vote-key)) err-already-voted)
        (asserts! (<= stacks-block-height (get end-block proposal)) err-proposal-expired)

        ;; Record the vote
        (map-set proposal-votes vote-key {
            vote: vote-yes,
            weight: vote-weight
        })

        ;; Update proposal vote counts
        (map-set proposals proposal-id (merge proposal {
            yes-votes: (if vote-yes (+ (get yes-votes proposal) vote-weight) (get yes-votes proposal)),
            no-votes: (if vote-yes (get no-votes proposal) (+ (get no-votes proposal) vote-weight))
        }))

        (ok true)
    )
)

;; Execute a proposal after voting period ends
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-invalid-proposal))
            (total-votes (+ (get yes-votes proposal) (get no-votes proposal)))
            (total-tenants (var-get total-units))
            (quorum-needed (/ (* total-tenants (var-get quorum-percentage)) u100))
            (approval-needed (/ (* total-votes (var-get approval-threshold)) u100))
        )
        (asserts! (> stacks-block-height (get end-block proposal)) err-proposal-active)
        (asserts! (is-eq (get executed proposal) false) err-invalid-proposal)

        ;; Check quorum
        (asserts! (>= total-votes quorum-needed) err-insufficient-votes)

        ;; Check approval threshold
        (let
            (
                (approved (>= (get yes-votes proposal) approval-needed))
            )
            (map-set proposals proposal-id (merge proposal {
                executed: true,
                approved: approved
            }))

            (ok approved)
        )
    )
)

;; Pay maintenance fees
(define-public (pay-maintenance-fee)
    (let
        (
            (tenant-info (unwrap! (map-get? tenants tx-sender) err-not-tenant))
            (fee-amount (var-get maintenance-fee-per-unit))
            (current-contribution (default-to u0 (map-get? maintenance-contributions tx-sender)))
        )
        (asserts! (get is-active tenant-info) err-not-tenant)

        ;; Transfer STX to contract
        (try! (stx-transfer? fee-amount tx-sender (as-contract tx-sender)))

        ;; Update contribution record
        (map-set maintenance-contributions tx-sender (+ current-contribution fee-amount))

        ;; Update tenant fees paid
        (map-set tenants tx-sender (merge tenant-info {
            fees-paid: (+ (get fees-paid tenant-info) fee-amount)
        }))

        (ok true)
    )
)

;; Owner can update governance parameters
(define-public (update-voting-period (new-period uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set voting-period new-period)
        (ok true)
    )
)

(define-public (update-quorum-percentage (new-quorum uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-quorum u100) err-invalid-proposal)
        (var-set quorum-percentage new-quorum)
        (ok true)
    )
)

(define-public (update-approval-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-threshold u100) err-invalid-proposal)
        (var-set approval-threshold new-threshold)
        (ok true)
    )
)

(define-public (update-maintenance-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set maintenance-fee-per-unit new-fee)
        (ok true)
    )
)

;; Read-Only Functions

(define-read-only (get-tenant-info (tenant principal))
    (ok (map-get? tenants tenant))
)

(define-read-only (get-unit-info (unit-number uint))
    (ok (map-get? units unit-number))
)

(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? proposal-votes {proposal-id: proposal-id, voter: voter}))
)

(define-read-only (get-maintenance-contribution (tenant principal))
    (ok (default-to u0 (map-get? maintenance-contributions tenant)))
)

(define-read-only (get-total-units)
    (ok (var-get total-units))
)

(define-read-only (get-proposal-count)
    (ok (var-get proposal-count))
)

(define-read-only (get-voting-parameters)
    (ok {
        voting-period: (var-get voting-period),
        quorum-percentage: (var-get quorum-percentage),
        approval-threshold: (var-get approval-threshold),
        maintenance-fee: (var-get maintenance-fee-per-unit)
    })
)

(define-read-only (get-contract-balance)
    (ok (stx-get-balance (as-contract tx-sender)))
)

;; Check if address is a tenant
(define-read-only (is-tenant (address principal))
    (match (map-get? tenants address)
        tenant-data (ok (get is-active tenant-data))
        (ok false)
    )
)

;; Get proposal status and results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal (ok {
            total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
            yes-votes: (get yes-votes proposal),
            no-votes: (get no-votes proposal),
            is-active: (<= stacks-block-height (get end-block proposal)),
            executed: (get executed proposal),
            approved: (get approved proposal)
        })
        err-invalid-proposal
    )
)
