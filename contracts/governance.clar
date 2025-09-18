;; TeachDAO Governance Contract
;; Handles proposal creation, voting, and execution for the Teacher DAO

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u201))
(define-constant ERR_ALREADY_VOTED (err u202))
(define-constant ERR_VOTING_ENDED (err u203))
(define-constant ERR_VOTING_NOT_ENDED (err u204))
(define-constant ERR_PROPOSAL_EXECUTED (err u205))
(define-constant ERR_INSUFFICIENT_QUORUM (err u206))
(define-constant ERR_MEMBER_NOT_FOUND (err u207))
(define-constant ERR_MEMBER_INACTIVE (err u208))

;; Proposal status constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_PASSED u2)
(define-constant STATUS_REJECTED u3)
(define-constant STATUS_EXECUTED u4)

;; Voting duration (in blocks)
(define-constant VOTING_DURATION u144) ;; ~24 hours assuming 10-minute blocks

;; Quorum requirement (percentage of total members needed)
(define-constant QUORUM_PERCENTAGE u30) ;; 30%

;; Data structures
(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    start-block: uint,
    end-block: uint,
    votes-for: uint,
    votes-against: uint,
    total-votes: uint,
    status: uint,
    executed: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  {
    support: bool,
    voting-power: uint,
    block-height: uint
  }
)

;; Data variables
(define-data-var proposal-count uint u0)
(define-data-var min-proposal-threshold uint u1) ;; Minimum voting power to create proposal

;; Public functions

;; Create a new proposal
(define-public (create-proposal 
    (title (string-ascii 100)) 
    (description (string-utf8 500))
  )
  (let 
    (
      (proposal-id (+ (var-get proposal-count) u1))
    )
    
    ;; Create the proposal (simplified - no cross-contract calls per requirements)
    (map-set proposals proposal-id {
      proposer: tx-sender,
      title: title,
      description: description,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height VOTING_DURATION),
      votes-for: u0,
      votes-against: u0,
      total-votes: u0,
      status: STATUS_ACTIVE,
      executed: false
    })
    
    ;; Update proposal count
    (var-set proposal-count proposal-id)
    
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote (proposal-id uint) (support bool))
  (let 
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (voter tx-sender)
      (vote-key { proposal-id: proposal-id, voter: voter })
      (voting-power u1) ;; Default voting power
    )
    
    ;; Check if proposal exists and is active
    (asserts! (is-eq (get status proposal) STATUS_ACTIVE) ERR_VOTING_ENDED)
    (asserts! (<= stacks-block-height (get end-block proposal)) ERR_VOTING_ENDED)
    
    ;; Check if voter hasn't voted yet
    (asserts! (is-none (map-get? votes vote-key)) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set votes vote-key {
      support: support,
      voting-power: voting-power,
      block-height: stacks-block-height
    })
    
    ;; Update proposal vote counts
    (map-set proposals proposal-id 
      (merge proposal {
        votes-for: (if support 
          (+ (get votes-for proposal) voting-power)
          (get votes-for proposal)
        ),
        votes-against: (if (not support)
          (+ (get votes-against proposal) voting-power)
          (get votes-against proposal)
        ),
        total-votes: (+ (get total-votes proposal) voting-power)
      })
    )
    
    (ok true)
  )
)

;; Finalize a proposal (can be called by anyone after voting period)
(define-public (finalize-proposal (proposal-id uint))
  (let 
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
      (required-quorum u3) ;; Simple quorum requirement
    )
    
    ;; Check if voting period has ended
    (asserts! (> stacks-block-height (get end-block proposal)) ERR_VOTING_NOT_ENDED)
    (asserts! (is-eq (get status proposal) STATUS_ACTIVE) ERR_PROPOSAL_EXECUTED)
    
    ;; Check if quorum was met
    (asserts! (>= (get total-votes proposal) required-quorum) ERR_INSUFFICIENT_QUORUM)
    
    ;; Determine if proposal passed
    (let ((proposal-passed (> (get votes-for proposal) (get votes-against proposal))))
      (map-set proposals proposal-id 
        (merge proposal {
          status: (if proposal-passed STATUS_PASSED STATUS_REJECTED)
        })
      )
      
      (ok proposal-passed)
    )
  )
)

;; Execute a passed proposal (placeholder - would contain specific execution logic)
(define-public (execute-proposal (proposal-id uint))
  (let 
    (
      (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
    )
    
    ;; Check if proposal passed and hasn't been executed
    (asserts! (is-eq (get status proposal) STATUS_PASSED) ERR_UNAUTHORIZED)
    (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)
    
    ;; Mark as executed
    (map-set proposals proposal-id 
      (merge proposal {
        status: STATUS_EXECUTED,
        executed: true
      })
    )
    
    ;; TODO: Add specific execution logic based on proposal type
    (ok true)
  )
)

;; Update minimum proposal threshold (only owner)
(define-public (set-proposal-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set min-proposal-threshold new-threshold)
    (ok true)
  )
)

;; Read-only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get total proposal count
(define-read-only (get-proposal-count)
  (var-get proposal-count)
)

;; Check if proposal is active
(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal 
      (and 
        (is-eq (get status proposal) STATUS_ACTIVE)
        (<= stacks-block-height (get end-block proposal))
      )
    false
  )
)

;; Get current quorum requirement
(define-read-only (get-quorum-requirement)
  u3 ;; Simple static quorum
)

;; Check if user has voted on proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
  (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
  (match (map-get? proposals proposal-id)
    proposal 
      (some {
        votes-for: (get votes-for proposal),
        votes-against: (get votes-against proposal),
        total-votes: (get total-votes proposal),
        status: (get status proposal),
        quorum-met: (>= (get total-votes proposal) u3)
      })
    none
  )
)

;; Get minimum proposal threshold
(define-read-only (get-proposal-threshold)
  (var-get min-proposal-threshold)
)

