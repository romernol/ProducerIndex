;; title: ProducerIndex
;; version: 1.0.0
;; summary: Digital content producer reputation oracle
;; description: Measures engagement authenticity, output quality, and audience retention
;;              with network effect scoring multipliers for content producers

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-multiplier (err u105))

;; Score bounds
(define-constant min-score u0)
(define-constant max-score u100)
(define-constant base-multiplier u100) ;; 1.00x in basis points

;; data vars
(define-data-var total-producers uint u0)
(define-data-var global-network-multiplier uint u100) ;; starts at 1.00x

;; data maps
;; Producer profile with reputation metrics
(define-map producers
    principal
    {
        engagement-score: uint,
        quality-score: uint,
        retention-score: uint,
        total-content: uint,
        active-since: uint,
        last-updated: uint,
        verified: bool
    }
)

;; Network effect multipliers based on producer connections
(define-map producer-multipliers
    principal
    {
        network-multiplier: uint, ;; in basis points (100 = 1.00x)
        connection-count: uint,
        reputation-boost: uint
    }
)

;; Producer endorsements (reputation network)
(define-map endorsements
    { endorser: principal, producer: principal }
    {
        timestamp: uint,
        weight: uint
    }
)

;; Content pieces tracked for quality metrics
(define-map content-records
    { producer: principal, content-id: uint }
    {
        quality-score: uint,
        engagement-score: uint,
        retention-score: uint,
        timestamp: uint
    }
)

;; Producer content counter
(define-map producer-content-count principal uint)

;; public functions

;; Register a new producer
(define-public (register-producer)
    (let
        (
            (producer tx-sender)
        )
        (asserts! (is-none (map-get? producers producer)) err-already-exists)
        (map-set producers producer
            {
                engagement-score: u50,
                quality-score: u50,
                retention-score: u50,
                total-content: u0,
                active-since: stacks-block-height,
                last-updated: stacks-block-height,
                verified: false
            }
        )
        (map-set producer-multipliers producer
            {
                network-multiplier: base-multiplier,
                connection-count: u0,
                reputation-boost: u0
            }
        )
        (var-set total-producers (+ (var-get total-producers) u1))
        (ok true)
    )
)

;; Submit content with initial metrics
(define-public (submit-content (quality uint) (engagement uint) (retention uint))
    (let
        (
            (producer tx-sender)
            (producer-data (unwrap! (map-get? producers producer) err-not-found))
            (current-count (default-to u0 (map-get? producer-content-count producer)))
            (content-id (+ current-count u1))
        )
        ;; Validate scores
        (asserts! (and (>= quality min-score) (<= quality max-score)) err-invalid-score)
        (asserts! (and (>= engagement min-score) (<= engagement max-score)) err-invalid-score)
        (asserts! (and (>= retention min-score) (<= retention max-score)) err-invalid-score)

        ;; Record content
        (map-set content-records
            { producer: producer, content-id: content-id }
            {
                quality-score: quality,
                engagement-score: engagement,
                retention-score: retention,
                timestamp: stacks-block-height
            }
        )

        ;; Update producer content count
        (map-set producer-content-count producer content-id)

        ;; Update producer metrics (rolling average)
        (map-set producers producer
            (merge producer-data {
                engagement-score: (/ (+ (get engagement-score producer-data) engagement) u2),
                quality-score: (/ (+ (get quality-score producer-data) quality) u2),
                retention-score: (/ (+ (get retention-score producer-data) retention) u2),
                total-content: content-id,
                last-updated: stacks-block-height
            })
        )

        (ok content-id)
    )
)

;; Endorse another producer (builds network effect)
(define-public (endorse-producer (producer principal) (weight uint))
    (let
        (
            (endorser tx-sender)
            (endorser-data (unwrap! (map-get? producers endorser) err-not-found))
            (producer-data (unwrap! (map-get? producers producer) err-not-found))
            (producer-mult (unwrap! (map-get? producer-multipliers producer) err-not-found))
        )
        (asserts! (not (is-eq endorser producer)) err-unauthorized)
        (asserts! (and (>= weight u1) (<= weight u10)) err-invalid-score)

        ;; Record endorsement
        (map-set endorsements
            { endorser: endorser, producer: producer }
            {
                timestamp: stacks-block-height,
                weight: weight
            }
        )

        ;; Update producer network multiplier
        (let
            (
                (new-connection-count (+ (get connection-count producer-mult) u1))
                (new-boost (+ (get reputation-boost producer-mult) weight))
                (new-multiplier (+ base-multiplier (/ new-boost u10)))
            )
            (map-set producer-multipliers producer
                {
                    network-multiplier: new-multiplier,
                    connection-count: new-connection-count,
                    reputation-boost: new-boost
                }
            )
        )

        (ok true)
    )
)

;; Verify a producer (contract owner only)
(define-public (verify-producer (producer principal))
    (let
        (
            (producer-data (unwrap! (map-get? producers producer) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set producers producer
            (merge producer-data { verified: true })
        )
        (ok true)
    )
)

;; Update global network multiplier (contract owner only)
(define-public (update-global-multiplier (new-multiplier uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (and (>= new-multiplier u50) (<= new-multiplier u300)) err-invalid-multiplier)
        (var-set global-network-multiplier new-multiplier)
        (ok true)
    )
)

;; read only functions

;; Get producer profile
(define-read-only (get-producer (producer principal))
    (ok (unwrap! (map-get? producers producer) err-not-found))
)

;; Get producer multipliers
(define-read-only (get-producer-multipliers (producer principal))
    (ok (unwrap! (map-get? producer-multipliers producer) err-not-found))
)

;; Calculate composite reputation score with network effects
(define-read-only (get-reputation-score (producer principal))
    (let
        (
            (producer-data (unwrap! (map-get? producers producer) err-not-found))
            (multipliers (unwrap! (map-get? producer-multipliers producer) err-not-found))
            (base-score (/
                (+
                    (get engagement-score producer-data)
                    (get quality-score producer-data)
                    (get retention-score producer-data)
                )
                u3
            ))
            (multiplied-score (/ (* base-score (get network-multiplier multipliers)) base-multiplier))
            (global-adjusted (/ (* multiplied-score (var-get global-network-multiplier)) base-multiplier))
        )
        (ok {
            base-score: base-score,
            network-multiplier: (get network-multiplier multipliers),
            final-score: global-adjusted,
            verified: (get verified producer-data)
        })
    )
)

;; Get content record
(define-read-only (get-content (producer principal) (content-id uint))
    (ok (unwrap! (map-get? content-records { producer: producer, content-id: content-id }) err-not-found))
)

;; Get endorsement
(define-read-only (get-endorsement (endorser principal) (producer principal))
    (ok (map-get? endorsements { endorser: endorser, producer: producer }))
)

;; Get total producers count
(define-read-only (get-total-producers)
    (ok (var-get total-producers))
)

;; Get global network multiplier
(define-read-only (get-global-multiplier)
    (ok (var-get global-network-multiplier))
)

;; Check if producer is verified
(define-read-only (is-verified (producer principal))
    (match (map-get? producers producer)
        producer-data (ok (get verified producer-data))
        err-not-found
    )
)

;; Get producer content count
(define-read-only (get-content-count (producer principal))
    (ok (default-to u0 (map-get? producer-content-count producer)))
)
