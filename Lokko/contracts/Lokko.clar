;; Lokko - Digital Lock Management System
;; A smart contract for managing digital locks with access control

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-lock-engaged (err u104))
(define-constant err-lock-disengaged (err u105))
(define-constant err-invalid-time (err u106))

;; Data Variables
(define-data-var lock-counter uint u0)

;; Data Maps
(define-map locks
    { lock-id: uint }
    {
        owner: principal,
        name: (string-ascii 50),
        is-locked: bool,
        created-at: uint,
        last-modified: uint
    }
)

(define-map access-permissions
    { lock-id: uint, user: principal }
    { 
        can-lock: bool,
        can-unlock: bool,
        granted-at: uint,
        granted-by: principal
    }
)

(define-map lock-history
    { lock-id: uint, sequence: uint }
    {
        action: (string-ascii 20),
        actor: principal,
        timestamp: uint
    }
)

(define-map lock-history-counter
    { lock-id: uint }
    { count: uint }
)

;; Read-Only Functions

(define-read-only (get-lock (lock-id uint))
    (ok (map-get? locks { lock-id: lock-id }))
)

(define-read-only (get-lock-status (lock-id uint))
    (match (map-get? locks { lock-id: lock-id })
        lock-data (ok (get is-locked lock-data))
        (err err-not-found)
    )
)

(define-read-only (get-access-permission (lock-id uint) (user principal))
    (ok (map-get? access-permissions { lock-id: lock-id, user: user }))
)

(define-read-only (get-lock-counter)
    (ok (var-get lock-counter))
)

(define-read-only (is-lock-owner (lock-id uint) (user principal))
    (match (map-get? locks { lock-id: lock-id })
        lock-data (ok (is-eq (get owner lock-data) user))
        (err err-not-found)
    )
)

(define-read-only (can-user-lock (lock-id uint) (user principal))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) (err err-not-found)))
            (permission (map-get? access-permissions { lock-id: lock-id, user: user }))
        )
        (ok (or 
            (is-eq (get owner lock-data) user)
            (match permission
                perm (get can-lock perm)
                false
            )
        ))
    )
)

(define-read-only (can-user-unlock (lock-id uint) (user principal))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) (err err-not-found)))
            (permission (map-get? access-permissions { lock-id: lock-id, user: user }))
        )
        (ok (or 
            (is-eq (get owner lock-data) user)
            (match permission
                perm (get can-unlock perm)
                false
            )
        ))
    )
)

(define-read-only (get-lock-history-entry (lock-id uint) (sequence uint))
    (ok (map-get? lock-history { lock-id: lock-id, sequence: sequence }))
)

(define-read-only (get-lock-history-count (lock-id uint))
    (match (map-get? lock-history-counter { lock-id: lock-id })
        counter (ok (get count counter))
        (ok u0)
    )
)

;; Private Functions

(define-private (record-history (lock-id uint) (action (string-ascii 20)))
    (let
        (
            (current-count (match (map-get? lock-history-counter { lock-id: lock-id })
                counter (get count counter)
                u0
            ))
        )
        (map-set lock-history
            { lock-id: lock-id, sequence: current-count }
            {
                action: action,
                actor: tx-sender,
                timestamp: stacks-block-height
            }
        )
        (map-set lock-history-counter
            { lock-id: lock-id }
            { count: (+ current-count u1) }
        )
        (ok true)
    )
)

;; Public Functions

(define-public (create-lock (name (string-ascii 50)))
    (let
        (
            (new-lock-id (+ (var-get lock-counter) u1))
        )
        (map-set locks
            { lock-id: new-lock-id }
            {
                owner: tx-sender,
                name: name,
                is-locked: false,
                created-at: stacks-block-height,
                last-modified: stacks-block-height
            }
        )
        (var-set lock-counter new-lock-id)
        (unwrap! (record-history new-lock-id "created") (err u999))
        (ok new-lock-id)
    )
)

(define-public (engage-lock (lock-id uint))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
            (has-permission (unwrap! (can-user-lock lock-id tx-sender) err-unauthorized))
        )
        (asserts! has-permission err-unauthorized)
        (asserts! (not (get is-locked lock-data)) err-lock-engaged)
        
        (map-set locks
            { lock-id: lock-id }
            (merge lock-data { 
                is-locked: true,
                last-modified: stacks-block-height
            })
        )
        (unwrap! (record-history lock-id "locked") (err u999))
        (ok true)
    )
)

(define-public (disengage-lock (lock-id uint))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
            (has-permission (unwrap! (can-user-unlock lock-id tx-sender) err-unauthorized))
        )
        (asserts! has-permission err-unauthorized)
        (asserts! (get is-locked lock-data) err-lock-disengaged)
        
        (map-set locks
            { lock-id: lock-id }
            (merge lock-data { 
                is-locked: false,
                last-modified: stacks-block-height
            })
        )
        (unwrap! (record-history lock-id "unlocked") (err u999))
        (ok true)
    )
)

(define-public (grant-access (lock-id uint) (user principal) (can-lock bool) (can-unlock bool))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
        )
        (asserts! (is-eq (get owner lock-data) tx-sender) err-owner-only)
        
        (map-set access-permissions
            { lock-id: lock-id, user: user }
            {
                can-lock: can-lock,
                can-unlock: can-unlock,
                granted-at: stacks-block-height,
                granted-by: tx-sender
            }
        )
        (unwrap! (record-history lock-id "access-granted") (err u999))
        (ok true)
    )
)

(define-public (revoke-access (lock-id uint) (user principal))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
        )
        (asserts! (is-eq (get owner lock-data) tx-sender) err-owner-only)
        (asserts! (map-delete access-permissions { lock-id: lock-id, user: user }) err-not-found)
        (unwrap! (record-history lock-id "access-revoked") (err u999))
        (ok true)
    )
)

(define-public (transfer-ownership (lock-id uint) (new-owner principal))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
        )
        (asserts! (is-eq (get owner lock-data) tx-sender) err-owner-only)
        
        (map-set locks
            { lock-id: lock-id }
            (merge lock-data { 
                owner: new-owner,
                last-modified: stacks-block-height
            })
        )
        (unwrap! (record-history lock-id "ownership-transfer") (err u999))
        (ok true)
    )
)

(define-public (update-lock-name (lock-id uint) (new-name (string-ascii 50)))
    (let
        (
            (lock-data (unwrap! (map-get? locks { lock-id: lock-id }) err-not-found))
        )
        (asserts! (is-eq (get owner lock-data) tx-sender) err-owner-only)
        
        (map-set locks
            { lock-id: lock-id }
            (merge lock-data { 
                name: new-name,
                last-modified: stacks-block-height
            })
        )
        (unwrap! (record-history lock-id "name-updated") (err u999))
        (ok true)
    )
)