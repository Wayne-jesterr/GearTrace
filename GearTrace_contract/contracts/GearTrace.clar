;; title: GearTrace
;; version: 1.0.0
;; summary: NFT-based auto part tracking system for authentication and recall management
;; description: Assigns an NFT to each auto part for on-chain tracking, enabling instant
;;              authentication and rapid recall management through smart contracts.

;; traits
;;

;; token definitions
;; Define the NFT for auto parts
(define-non-fungible-token auto-part uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-authorized (err u103))
(define-constant err-invalid-part (err u104))
(define-constant err-already-recalled (err u105))

;; data vars
;;
(define-data-var last-part-id uint u0)

;; data maps
;;
;; Store auto part details
(define-map parts
    uint
    {
        part-number: (string-ascii 50),
        manufacturer: (string-ascii 100),
        manufacture-date: uint,
        category: (string-ascii 50),
        serial-number: (string-ascii 100),
        is-recalled: bool,
        recall-date: (optional uint),
        recall-reason: (optional (string-utf8 500))
    }
)

;; Map to track authorized manufacturers
(define-map authorized-manufacturers principal bool)

;; Map to track part authenticity verifications
(define-map verification-history
    uint
    (list 50 {verifier: principal, timestamp: uint, verified: bool})
)

;; public functions
;;

;; Initialize contract and set contract owner as authorized manufacturer
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers contract-owner true))
    )
)

;; Add authorized manufacturer (only contract owner can do this)
(define-public (add-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer true))
    )
)

;; Remove authorized manufacturer (only contract owner can do this)
(define-public (remove-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer false))
    )
)

;; Mint a new auto part NFT (only authorized manufacturers)
(define-public (mint-part
    (part-number (string-ascii 50))
    (manufacturer (string-ascii 100))
    (manufacture-date uint)
    (category (string-ascii 50))
    (serial-number (string-ascii 100))
    (recipient principal)
)
    (let
        (
            (new-part-id (+ (var-get last-part-id) u1))
        )
        (asserts! (default-to false (map-get? authorized-manufacturers tx-sender)) err-not-authorized)
        (try! (nft-mint? auto-part new-part-id recipient))
        (map-set parts new-part-id {
            part-number: part-number,
            manufacturer: manufacturer,
            manufacture-date: manufacture-date,
            category: category,
            serial-number: serial-number,
            is-recalled: false,
            recall-date: none,
            recall-reason: none
        })
        (var-set last-part-id new-part-id)
        (ok new-part-id)
    )
)

;; Transfer auto part NFT
(define-public (transfer-part (part-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (try! (nft-transfer? auto-part part-id sender recipient))
        (ok true)
    )
)

;; Issue a recall for a specific part (only authorized manufacturers)
(define-public (issue-recall (part-id uint) (reason (string-utf8 500)))
    (let
        (
            (part-data (unwrap! (map-get? parts part-id) err-not-found))
        )
        (asserts! (default-to false (map-get? authorized-manufacturers tx-sender)) err-not-authorized)
        (asserts! (is-eq (get is-recalled part-data) false) err-already-recalled)
        (map-set parts part-id (merge part-data {
            is-recalled: true,
            recall-date: (some stacks-block-height),
            recall-reason: (some reason)
        }))
        (ok true)
    )
)

;; Clear a recall for a specific part (only authorized manufacturers)
(define-public (clear-recall (part-id uint))
    (let
        (
            (part-data (unwrap! (map-get? parts part-id) err-not-found))
        )
        (asserts! (default-to false (map-get? authorized-manufacturers tx-sender)) err-not-authorized)
        (map-set parts part-id (merge part-data {
            is-recalled: false,
            recall-date: none,
            recall-reason: none
        }))
        (ok true)
    )
)

;; Verify part authenticity
(define-public (verify-part (part-id uint) (verified bool))
    (let
        (
            (existing-history (default-to (list) (map-get? verification-history part-id)))
            (new-verification {verifier: tx-sender, timestamp: stacks-block-height, verified: verified})
        )
        (asserts! (is-some (map-get? parts part-id)) err-not-found)
        (map-set verification-history part-id
            (unwrap-panic (as-max-len? (append existing-history new-verification) u50))
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get part details by ID
(define-read-only (get-part-details (part-id uint))
    (ok (map-get? parts part-id))
)

;; Get part owner
(define-read-only (get-part-owner (part-id uint))
    (ok (nft-get-owner? auto-part part-id))
)

;; Check if part is recalled
(define-read-only (is-part-recalled (part-id uint))
    (match (map-get? parts part-id)
        part-data (ok (get is-recalled part-data))
        err-not-found
    )
)

;; Get recall information
(define-read-only (get-recall-info (part-id uint))
    (match (map-get? parts part-id)
        part-data (ok {
            is-recalled: (get is-recalled part-data),
            recall-date: (get recall-date part-data),
            recall-reason: (get recall-reason part-data)
        })
        err-not-found
    )
)

;; Check if an address is an authorized manufacturer
(define-read-only (is-authorized-manufacturer (manufacturer principal))
    (ok (default-to false (map-get? authorized-manufacturers manufacturer)))
)

;; Get verification history for a part
(define-read-only (get-verification-history (part-id uint))
    (ok (map-get? verification-history part-id))
)

;; Get the last part ID minted
(define-read-only (get-last-part-id)
    (ok (var-get last-part-id))
)

;; Get the contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
