;; TeachDAO Membership Contract
;; Manages member registration and membership status for the Teacher DAO

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_MEMBER_EXISTS (err u101))
(define-constant ERR_MEMBER_NOT_FOUND (err u102))
(define-constant ERR_INVALID_ROLE (err u103))
(define-constant ERR_MEMBER_INACTIVE (err u104))

;; Member roles
(define-constant ROLE_TEACHER u1)
(define-constant ROLE_ADMIN u2)
(define-constant ROLE_PRINCIPAL u3)
(define-constant ROLE_BOARD_MEMBER u4)

;; Data structures
(define-map members 
  principal 
  {
    role: uint,
    voting-power: uint,
    active: bool,
    joined-at: uint
  }
)

(define-map member-count-by-role 
  uint 
  uint
)

;; Data variables
(define-data-var total-members uint u0)
(define-data-var membership-fee uint u1000000) ;; 1 STX in microSTX

;; Public functions

;; Register a new member
(define-public (register-member (member principal) (role uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? members member)) ERR_MEMBER_EXISTS)
    (asserts! (and (>= role ROLE_TEACHER) (<= role ROLE_BOARD_MEMBER)) ERR_INVALID_ROLE)
    
    (let ((voting-power (get-voting-power-for-role role)))
      (map-set members member {
        role: role,
        voting-power: voting-power,
        active: true,
        joined-at: stacks-block-height
      })
      
      ;; Update counters
      (var-set total-members (+ (var-get total-members) u1))
      (map-set member-count-by-role role 
        (+ (default-to u0 (map-get? member-count-by-role role)) u1))
      
      (ok true)
    )
  )
)

;; Self-register as a teacher (public function)
(define-public (self-register-teacher)
  (begin
    (asserts! (is-none (map-get? members tx-sender)) ERR_MEMBER_EXISTS)
    
    (map-set members tx-sender {
      role: ROLE_TEACHER,
      voting-power: u1,
      active: true,
      joined-at: stacks-block-height
    })
    
    ;; Update counters
    (var-set total-members (+ (var-get total-members) u1))
    (map-set member-count-by-role ROLE_TEACHER 
      (+ (default-to u0 (map-get? member-count-by-role ROLE_TEACHER)) u1))
    
    (ok true)
  )
)

;; Update member status
(define-public (update-member-status (member principal) (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? members member)) ERR_MEMBER_NOT_FOUND)
    
    (let ((member-data (unwrap-panic (map-get? members member))))
      (map-set members member 
        (merge member-data { active: active })
      )
      (ok true)
    )
  )
)

;; Update membership fee
(define-public (set-membership-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set membership-fee new-fee)
    (ok true)
  )
)

;; Read-only functions

;; Get member information
(define-read-only (get-member (member principal))
  (map-get? members member)
)

;; Check if member is active
(define-read-only (is-member-active (member principal))
  (match (map-get? members member)
    member-data (get active member-data)
    false
  )
)

;; Get member voting power
(define-read-only (get-member-voting-power (member principal))
  (match (map-get? members member)
    member-data 
      (if (get active member-data)
        (some (get voting-power member-data))
        none
      )
    none
  )
)

;; Get total active members
(define-read-only (get-total-members)
  (var-get total-members)
)

;; Get member count by role
(define-read-only (get-member-count-by-role (role uint))
  (default-to u0 (map-get? member-count-by-role role))
)

;; Get membership fee
(define-read-only (get-membership-fee)
  (var-get membership-fee)
)

;; Check if address is a member
(define-read-only (is-member (address principal))
  (is-some (map-get? members address))
)

;; Get member role
(define-read-only (get-member-role (member principal))
  (match (map-get? members member)
    member-data (some (get role member-data))
    none
  )
)

;; Private functions

;; Calculate voting power based on role
(define-private (get-voting-power-for-role (role uint))
  (if (is-eq role ROLE_PRINCIPAL)
    u5
    (if (is-eq role ROLE_ADMIN)
      u3
      (if (is-eq role ROLE_BOARD_MEMBER)
        u4
        u1  ;; ROLE_TEACHER
      )
    )
  )
)

;; Validate member can vote
(define-read-only (can-member-vote (member principal))
  (match (map-get? members member)
    member-data (get active member-data)
    false
  )
)

