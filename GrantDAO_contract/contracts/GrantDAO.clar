;; title: GrantDAO
;; version: 1.0.0
;; summary: Research funding allocation protocol with project prioritization
;; description: A DAO-based grant management system that allows members to propose research projects,
;;              vote on priorities, and allocate funding based on community consensus.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-project-not-found (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-project-already-funded (err u105))
(define-constant err-project-not-approved (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-project-exists (err u108))
(define-constant err-voting-closed (err u109))

;; Minimum votes required for a project to be approved
(define-constant min-approval-votes u3)

;; Data Variables
(define-data-var project-id-nonce uint u0)
(define-data-var total-treasury uint u0)

;; Data Maps

;; DAO Members
(define-map members principal bool)

;; Projects: stores all submitted grant proposals
(define-map projects
    uint
    {
        proposer: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        requested-amount: uint,
        votes-for: uint,
        votes-against: uint,
        is-approved: bool,
        is-funded: bool,
        created-at: uint
    }
)

;; Track which members have voted on which projects
(define-map project-votes
    { project-id: uint, voter: principal }
    { vote: bool }
)

;; Project priorities (calculated based on votes)
(define-map project-priority
    uint
    uint
)

;; Private Functions

(define-private (calculate-priority (votes-for uint) (votes-against uint))
    (if (> votes-for votes-against)
        (- votes-for votes-against)
        u0
    )
)

;; Public Functions

;; Initialize contract with initial treasury
(define-public (initialize-treasury (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set total-treasury (+ (var-get total-treasury) amount))
        (ok true)
    )
)

;; Add a new member to the DAO
(define-public (add-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set members member true))
    )
)

;; Remove a member from the DAO
(define-public (remove-member (member principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete members member))
    )
)

;; Submit a new research project proposal
(define-public (submit-project
    (title (string-ascii 100))
    (description (string-ascii 500))
    (requested-amount uint))
    (let
        (
            (project-id (+ (var-get project-id-nonce) u1))
        )
        (asserts! (is-some (map-get? members tx-sender)) err-not-member)
        (asserts! (> requested-amount u0) err-invalid-amount)

        (map-set projects project-id
            {
                proposer: tx-sender,
                title: title,
                description: description,
                requested-amount: requested-amount,
                votes-for: u0,
                votes-against: u0,
                is-approved: false,
                is-funded: false,
                created-at: stacks-block-height
            }
        )

        (map-set project-priority project-id u0)
        (var-set project-id-nonce project-id)
        (ok project-id)
    )
)

;; Vote on a project proposal (true for yes, false for no)
(define-public (vote-on-project (project-id uint) (vote-for bool))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
            (existing-vote (map-get? project-votes { project-id: project-id, voter: tx-sender }))
        )
        (asserts! (is-some (map-get? members tx-sender)) err-not-member)
        (asserts! (is-none existing-vote) err-already-voted)
        (asserts! (not (get is-funded project)) err-voting-closed)

        ;; Record the vote
        (map-set project-votes
            { project-id: project-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update vote counts
        (let
            (
                (new-votes-for (if vote-for (+ (get votes-for project) u1) (get votes-for project)))
                (new-votes-against (if vote-for (get votes-against project) (+ (get votes-against project) u1)))
                (new-priority (calculate-priority new-votes-for new-votes-against))
                (is-now-approved (>= new-votes-for min-approval-votes))
            )
            (map-set projects project-id
                (merge project {
                    votes-for: new-votes-for,
                    votes-against: new-votes-against,
                    is-approved: is-now-approved
                })
            )
            (map-set project-priority project-id new-priority)
            (ok true)
        )
    )
)

;; Allocate funds to an approved project
(define-public (allocate-funds (project-id uint))
    (let
        (
            (project (unwrap! (map-get? projects project-id) err-project-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (get is-approved project) err-project-not-approved)
        (asserts! (not (get is-funded project)) err-project-already-funded)
        (asserts! (>= (var-get total-treasury) (get requested-amount project)) err-insufficient-funds)

        ;; Deduct from treasury
        (var-set total-treasury (- (var-get total-treasury) (get requested-amount project)))

        ;; Mark project as funded
        (map-set projects project-id
            (merge project { is-funded: true })
        )

        (ok true)
    )
)

;; Contribute funds to the DAO treasury
(define-public (contribute-to-treasury (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (var-set total-treasury (+ (var-get total-treasury) amount))
        (ok true)
    )
)

;; Read-Only Functions

;; Check if an address is a member
(define-read-only (is-member (address principal))
    (default-to false (map-get? members address))
)

;; Get project details
(define-read-only (get-project (project-id uint))
    (map-get? projects project-id)
)

;; Get project priority score
(define-read-only (get-project-priority (project-id uint))
    (default-to u0 (map-get? project-priority project-id))
)

;; Get current treasury balance
(define-read-only (get-treasury-balance)
    (var-get total-treasury)
)

;; Get total number of projects submitted
(define-read-only (get-total-projects)
    (var-get project-id-nonce)
)

;; Check if a user has voted on a specific project
(define-read-only (has-voted (project-id uint) (voter principal))
    (is-some (map-get? project-votes { project-id: project-id, voter: voter }))
)

;; Get user's vote on a project
(define-read-only (get-vote (project-id uint) (voter principal))
    (map-get? project-votes { project-id: project-id, voter: voter })
)
