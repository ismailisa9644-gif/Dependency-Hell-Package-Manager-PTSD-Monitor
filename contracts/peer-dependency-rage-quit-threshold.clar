;; title: peer-dependency-rage-quit-threshold
;; version: 1.0.0
;; summary: Detects moment you delete node_modules and pray 'npm install' fixes everything
;; description: Monitors and logs developer rage-quit events, tracking the critical moments
;; when dependency resolution failures push developers to desperate measures.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-DEVELOPER-NOT-FOUND (err u202))
(define-constant ERR-EVENT-NOT-FOUND (err u203))
(define-constant ERR-OVERFLOW (err u204))

;; Rage-quit thresholds
(define-constant RAGE-QUIT-THRESHOLD u3) ;; Failed attempts before rage quit
(define-constant DESPERATION-LEVEL-CRITICAL u5) ;; Critical desperation level
(define-constant MAX-PRAYER-ATTEMPTS u10) ;; Maximum prayer-based fix attempts

;; Sanity levels
(define-constant SANITY-EXCELLENT u100)
(define-constant SANITY-GOOD u75)
(define-constant SANITY-DECLINING u50)
(define-constant SANITY-CRITICAL u25)
(define-constant SANITY-BROKEN u0)

;; Data Variables
(define-data-var total-rage-quits uint u0)
(define-data-var total-prayer-attempts uint u0)
(define-data-var total-successful-recoveries uint u0)
(define-data-var most-desperate-developer principal tx-sender)
(define-data-var highest-deletion-count uint u0)

;; Data Maps

;; Developer profile and stats
(define-map developer-profile
  { developer: principal }
  {
    total-rage-quits: uint,
    total-reinstalls: uint,
    successful-fixes: uint,
    failed-fixes: uint,
    current-sanity-level: uint,
    desperation-level: uint,
    joined-at: uint,
    last-event: uint,
    is-active: bool
  }
)

;; Rage-quit events
(define-map rage-quit-events
  { developer: principal, event-id: uint }
  {
    deletion-count: uint,
    installation-attempt: uint,
    time-in-hell-minutes: uint,
    error-message: (string-ascii 200),
    prayer-intensity: uint,
    timestamp: uint,
    was-successful: bool,
    resolution-method: (string-ascii 100)
  }
)

;; Event counter per developer
(define-map developer-event-counter
  { developer: principal }
  { count: uint }
)

;; Dependency conflict records
(define-map conflict-records
  { developer: principal, conflict-id: uint }
  {
    package-name: (string-ascii 100),
    conflicting-version: (string-ascii 50),
    required-version: (string-ascii 50),
    severity: (string-ascii 20),
    timestamp: uint,
    is-resolved: bool
  }
)

;; Prayer-based fix attempts
(define-map prayer-attempts
  { developer: principal, prayer-id: uint }
  {
    attempt-number: uint,
    desperation-level: uint,
    timestamp: uint,
    was-answered: bool,
    time-to-resolution: uint
  }
)

;; Recovery strategies
(define-map recovery-strategies
  { strategy-id: uint }
  {
    strategy-name: (string-ascii 100),
    success-count: uint,
    failure-count: uint,
    average-time-minutes: uint
  }
)

;; Public Functions

;; Register a new developer
(define-public (register-developer)
  (let
    (
      (existing-profile (map-get? developer-profile { developer: tx-sender }))
    )
    ;; Check if already registered
    (asserts! (is-none existing-profile) ERR-INVALID-INPUT)
    
    ;; Create developer profile
    (map-set developer-profile
      { developer: tx-sender }
      {
        total-rage-quits: u0,
        total-reinstalls: u0,
        successful-fixes: u0,
        failed-fixes: u0,
        current-sanity-level: SANITY-EXCELLENT,
        desperation-level: u0,
        joined-at: stacks-block-height,
        last-event: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Initialize event counter
    (map-set developer-event-counter
      { developer: tx-sender }
      { count: u0 }
    )
    
    (ok true)
  )
)

;; Record a rage-quit event
(define-public (record-rage-quit
  (deletion-count uint)
  (time-in-hell uint)
  (error-msg (string-ascii 200))
  (prayer-intensity uint)
)
  (let
    (
      (profile (unwrap! (map-get? developer-profile { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
      (event-data (unwrap! (map-get? developer-event-counter { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
      (event-id (get count event-data))
      (new-sanity (calculate-sanity-impact (get current-sanity-level profile) deletion-count))
      (new-desperation (+ (get desperation-level profile) u1))
    )
    ;; Validate inputs
    (asserts! (> deletion-count u0) ERR-INVALID-INPUT)
    (asserts! (<= prayer-intensity u10) ERR-INVALID-INPUT)
    
    ;; Record event
    (map-set rage-quit-events
      { developer: tx-sender, event-id: event-id }
      {
        deletion-count: deletion-count,
        installation-attempt: (+ (get total-reinstalls profile) u1),
        time-in-hell-minutes: time-in-hell,
        error-message: error-msg,
        prayer-intensity: prayer-intensity,
        timestamp: stacks-block-height,
        was-successful: false,
        resolution-method: ""
      }
    )
    
    ;; Update event counter
    (map-set developer-event-counter
      { developer: tx-sender }
      { count: (+ event-id u1) }
    )
    
    ;; Update profile
    (map-set developer-profile
      { developer: tx-sender }
      (merge profile {
        total-rage-quits: (+ (get total-rage-quits profile) u1),
        total-reinstalls: (+ (get total-reinstalls profile) u1),
        current-sanity-level: new-sanity,
        desperation-level: new-desperation,
        last-event: stacks-block-height
      })
    )
    
    ;; Update global stats
    (var-set total-rage-quits (+ (var-get total-rage-quits) u1))
    
    ;; Track highest deletion count
    (if (> deletion-count (var-get highest-deletion-count))
      (begin
        (var-set highest-deletion-count deletion-count)
        (var-set most-desperate-developer tx-sender)
      )
      true
    )
    
    (ok event-id)
  )
)

;; Record a prayer-based fix attempt
(define-public (record-prayer-attempt
  (prayer-id uint)
  (desperation uint)
)
  (let
    (
      (profile (unwrap! (map-get? developer-profile { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
    )
    ;; Validate inputs
    (asserts! (<= desperation u10) ERR-INVALID-INPUT)
    
    ;; Record prayer attempt
    (map-set prayer-attempts
      { developer: tx-sender, prayer-id: prayer-id }
      {
        attempt-number: prayer-id,
        desperation-level: desperation,
        timestamp: stacks-block-height,
        was-answered: false,
        time-to-resolution: u0
      }
    )
    
    ;; Update global stats
    (var-set total-prayer-attempts (+ (var-get total-prayer-attempts) u1))
    
    (ok true)
  )
)

;; Mark event as resolved
(define-public (mark-event-resolved
  (event-id uint)
  (resolution-method (string-ascii 100))
  (was-successful bool)
)
  (let
    (
      (profile (unwrap! (map-get? developer-profile { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
      (event (unwrap! (map-get? rage-quit-events { developer: tx-sender, event-id: event-id }) ERR-EVENT-NOT-FOUND))
    )
    ;; Update event
    (map-set rage-quit-events
      { developer: tx-sender, event-id: event-id }
      (merge event {
        was-successful: was-successful,
        resolution-method: resolution-method
      })
    )
    
    ;; Update profile based on outcome
    (if was-successful
      (begin
        (map-set developer-profile
          { developer: tx-sender }
          (merge profile {
            successful-fixes: (+ (get successful-fixes profile) u1),
            current-sanity-level: (min (+ (get current-sanity-level profile) u10) SANITY-EXCELLENT),
            desperation-level: (if (>= (get desperation-level profile) u1)
                                 (- (get desperation-level profile) u1)
                                 u0)
          })
        )
        (var-set total-successful-recoveries (+ (var-get total-successful-recoveries) u1))
      )
      (map-set developer-profile
        { developer: tx-sender }
        (merge profile {
          failed-fixes: (+ (get failed-fixes profile) u1)
        })
      )
    )
    
    (ok true)
  )
)

;; Record dependency conflict
(define-public (record-conflict
  (conflict-id uint)
  (package (string-ascii 100))
  (conflicting-ver (string-ascii 50))
  (required-ver (string-ascii 50))
  (severity (string-ascii 20))
)
  (let
    (
      (profile (unwrap! (map-get? developer-profile { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
    )
    ;; Validate inputs
    (asserts! (> (len package) u0) ERR-INVALID-INPUT)
    
    ;; Record conflict
    (map-set conflict-records
      { developer: tx-sender, conflict-id: conflict-id }
      {
        package-name: package,
        conflicting-version: conflicting-ver,
        required-version: required-ver,
        severity: severity,
        timestamp: stacks-block-height,
        is-resolved: false
      }
    )
    
    (ok true)
  )
)

;; Mark conflict as resolved
(define-public (resolve-conflict (conflict-id uint))
  (let
    (
      (profile (unwrap! (map-get? developer-profile { developer: tx-sender }) ERR-DEVELOPER-NOT-FOUND))
      (conflict (unwrap! (map-get? conflict-records { developer: tx-sender, conflict-id: conflict-id }) ERR-EVENT-NOT-FOUND))
    )
    ;; Update conflict status
    (map-set conflict-records
      { developer: tx-sender, conflict-id: conflict-id }
      (merge conflict { is-resolved: true })
    )
    
    (ok true)
  )
)

;; Update recovery strategy stats
(define-public (update-recovery-strategy
  (strategy-id uint)
  (strategy-name (string-ascii 100))
  (was-successful bool)
  (time-taken uint)
)
  (let
    (
      (existing-strategy (map-get? recovery-strategies { strategy-id: strategy-id }))
    )
    (match existing-strategy
      strategy
        ;; Update existing strategy
        (map-set recovery-strategies
          { strategy-id: strategy-id }
          {
            strategy-name: strategy-name,
            success-count: (if was-successful 
                             (+ (get success-count strategy) u1)
                             (get success-count strategy)),
            failure-count: (if was-successful
                             (get failure-count strategy)
                             (+ (get failure-count strategy) u1)),
            average-time-minutes: (/ (+ (get average-time-minutes strategy) time-taken) u2)
          }
        )
      ;; Create new strategy
      (map-set recovery-strategies
        { strategy-id: strategy-id }
        {
          strategy-name: strategy-name,
          success-count: (if was-successful u1 u0),
          failure-count: (if was-successful u0 u1),
          average-time-minutes: time-taken
        }
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get developer profile
(define-read-only (get-developer-profile (developer principal))
  (map-get? developer-profile { developer: developer })
)

;; Get rage-quit event
(define-read-only (get-rage-quit-event (developer principal) (event-id uint))
  (map-get? rage-quit-events { developer: developer, event-id: event-id })
)

;; Get prayer attempt
(define-read-only (get-prayer-attempt (developer principal) (prayer-id uint))
  (map-get? prayer-attempts { developer: developer, prayer-id: prayer-id })
)

;; Get conflict record
(define-read-only (get-conflict (developer principal) (conflict-id uint))
  (map-get? conflict-records { developer: developer, conflict-id: conflict-id })
)

;; Get recovery strategy
(define-read-only (get-recovery-strategy (strategy-id uint))
  (map-get? recovery-strategies { strategy-id: strategy-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-rage-quits: (var-get total-rage-quits),
    total-prayers: (var-get total-prayer-attempts),
    total-recoveries: (var-get total-successful-recoveries),
    most-desperate: (var-get most-desperate-developer),
    highest-deletions: (var-get highest-deletion-count)
  }
)

;; Calculate success rate
(define-read-only (get-success-rate (developer principal))
  (match (map-get? developer-profile { developer: developer })
    profile
      (let
        (
          (total-attempts (+ (get successful-fixes profile) (get failed-fixes profile)))
        )
        (if (is-eq total-attempts u0)
          (ok u0)
          (ok (/ (* (get successful-fixes profile) u100) total-attempts))
        )
      )
    ERR-DEVELOPER-NOT-FOUND
  )
)

;; Get event count
(define-read-only (get-event-count (developer principal))
  (match (map-get? developer-event-counter { developer: developer })
    counter (ok (get count counter))
    ERR-DEVELOPER-NOT-FOUND
  )
)

;; Check if developer needs help
(define-read-only (needs-intervention (developer principal))
  (match (map-get? developer-profile { developer: developer })
    profile
      (ok (or 
        (<= (get current-sanity-level profile) SANITY-CRITICAL)
        (>= (get desperation-level profile) DESPERATION-LEVEL-CRITICAL)
        (>= (get total-rage-quits profile) MAX-PRAYER-ATTEMPTS)
      ))
    ERR-DEVELOPER-NOT-FOUND
  )
)

;; Private Functions

;; Calculate sanity impact
(define-private (calculate-sanity-impact (current-sanity uint) (deletion-count uint))
  (let
    (
      (impact (* deletion-count u5))
    )
    (if (>= current-sanity impact)
      (- current-sanity impact)
      SANITY-BROKEN
    )
  )
)

;; Helper function for minimum
(define-private (min (a uint) (b uint))
  (if (< a b) a b)
)

