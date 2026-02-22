;; title: node-modules-black-hole-mass
;; version: 1.0.0
;; summary: Measures how 'hello world' requires 300MB of packages with 47 critical vulnerabilities
;; description: Chronicles the ever-expanding mass of node_modules directories,
;; tracking package sizes, vulnerability counts, and dependency bloat metrics.

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-PROJECT-EXISTS (err u102))
(define-constant ERR-PROJECT-NOT-FOUND (err u103))
(define-constant ERR-OVERFLOW (err u104))

;; Thresholds for alerts
(define-constant BLOAT-WARNING-THRESHOLD u100) ;; MB
(define-constant VULNERABILITY-CRITICAL-THRESHOLD u10)
(define-constant DEPENDENCY-COUNT-WARNING u100)

;; Data Variables
(define-data-var total-projects-tracked uint u0)
(define-data-var total-vulnerabilities-found uint u0)
(define-data-var largest-node-modules-size uint u0)
(define-data-var most-vulnerable-project (string-ascii 100) "")

;; Data Maps

;; Project metrics tracking
(define-map project-metrics
  { project-id: (string-ascii 100) }
  {
    owner: principal,
    package-size-mb: uint,
    dependency-count: uint,
    critical-vulnerabilities: uint,
    actual-code-lines: uint,
    created-at: uint,
    last-updated: uint,
    is-active: bool
  }
)

;; Historical snapshots of project metrics
(define-map project-history
  { project-id: (string-ascii 100), snapshot-id: uint }
  {
    package-size-mb: uint,
    dependency-count: uint,
    critical-vulnerabilities: uint,
    timestamp: uint,
    bloat-ratio: uint
  }
)

;; Tracks snapshot count per project
(define-map project-snapshot-counter
  { project-id: (string-ascii 100) }
  { count: uint }
)

;; Vulnerability details
(define-map vulnerability-records
  { project-id: (string-ascii 100), vuln-id: uint }
  {
    severity: (string-ascii 20),
    package-name: (string-ascii 100),
    discovered-at: uint,
    is-fixed: bool
  }
)

;; Bloat alerts triggered
(define-map bloat-alerts
  { project-id: (string-ascii 100), alert-id: uint }
  {
    alert-type: (string-ascii 50),
    triggered-at: uint,
    metric-value: uint
  }
)

;; Public Functions

;; Register a new project for tracking
(define-public (register-project 
  (project-id (string-ascii 100))
  (initial-size uint)
  (dependency-count uint)
  (code-lines uint)
)
  (let
    (
      (existing-project (map-get? project-metrics { project-id: project-id }))
    )
    ;; Validate inputs
    (asserts! (> (len project-id) u0) ERR-INVALID-INPUT)
    (asserts! (is-none existing-project) ERR-PROJECT-EXISTS)
    
    ;; Store project metrics
    (map-set project-metrics
      { project-id: project-id }
      {
        owner: tx-sender,
        package-size-mb: initial-size,
        dependency-count: dependency-count,
        critical-vulnerabilities: u0,
        actual-code-lines: code-lines,
        created-at: stacks-block-height,
        last-updated: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Initialize snapshot counter
    (map-set project-snapshot-counter
      { project-id: project-id }
      { count: u0 }
    )
    
    ;; Update global stats
    (var-set total-projects-tracked (+ (var-get total-projects-tracked) u1))
    
    ;; Update largest size if applicable
    (if (> initial-size (var-get largest-node-modules-size))
      (var-set largest-node-modules-size initial-size)
      true
    )
    
    (ok true)
  )
)

;; Update project metrics
(define-public (update-metrics
  (project-id (string-ascii 100))
  (new-size uint)
  (new-dependency-count uint)
  (new-vulnerabilities uint)
)
  (let
    (
      (project (unwrap! (map-get? project-metrics { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (snapshot-data (unwrap! (map-get? project-snapshot-counter { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (snapshot-id (get count snapshot-data))
      (bloat-ratio (calculate-bloat-ratio new-size (get actual-code-lines project)))
    )
    ;; Verify authorization
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    
    ;; Create historical snapshot
    (map-set project-history
      { project-id: project-id, snapshot-id: snapshot-id }
      {
        package-size-mb: new-size,
        dependency-count: new-dependency-count,
        critical-vulnerabilities: new-vulnerabilities,
        timestamp: stacks-block-height,
        bloat-ratio: bloat-ratio
      }
    )
    
    ;; Update snapshot counter
    (map-set project-snapshot-counter
      { project-id: project-id }
      { count: (+ snapshot-id u1) }
    )
    
    ;; Update current metrics
    (map-set project-metrics
      { project-id: project-id }
      (merge project {
        package-size-mb: new-size,
        dependency-count: new-dependency-count,
        critical-vulnerabilities: new-vulnerabilities,
        last-updated: stacks-block-height
      })
    )
    
    ;; Update global vulnerability count
    (var-set total-vulnerabilities-found 
      (+ (var-get total-vulnerabilities-found) new-vulnerabilities)
    )
    
    ;; Check and trigger alerts
    (unwrap! (check-and-trigger-alerts project-id new-size new-dependency-count new-vulnerabilities) ERR-OVERFLOW)
    
    ;; Update largest size if applicable
    (if (> new-size (var-get largest-node-modules-size))
      (var-set largest-node-modules-size new-size)
      true
    )
    
    ;; Track most vulnerable project
    (if (> new-vulnerabilities VULNERABILITY-CRITICAL-THRESHOLD)
      (var-set most-vulnerable-project project-id)
      true
    )
    
    (ok true)
  )
)

;; Record a new vulnerability
(define-public (record-vulnerability
  (project-id (string-ascii 100))
  (vuln-id uint)
  (severity (string-ascii 20))
  (package-name (string-ascii 100))
)
  (let
    (
      (project (unwrap! (map-get? project-metrics { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Verify authorization
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    (asserts! (> (len package-name) u0) ERR-INVALID-INPUT)
    
    ;; Store vulnerability record
    (map-set vulnerability-records
      { project-id: project-id, vuln-id: vuln-id }
      {
        severity: severity,
        package-name: package-name,
        discovered-at: stacks-block-height,
        is-fixed: false
      }
    )
    
    (ok true)
  )
)

;; Mark vulnerability as fixed
(define-public (mark-vulnerability-fixed
  (project-id (string-ascii 100))
  (vuln-id uint)
)
  (let
    (
      (project (unwrap! (map-get? project-metrics { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
      (vuln (unwrap! (map-get? vulnerability-records { project-id: project-id, vuln-id: vuln-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Verify authorization
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    
    ;; Update vulnerability status
    (map-set vulnerability-records
      { project-id: project-id, vuln-id: vuln-id }
      (merge vuln { is-fixed: true })
    )
    
    (ok true)
  )
)

;; Deactivate project tracking
(define-public (deactivate-project (project-id (string-ascii 100)))
  (let
    (
      (project (unwrap! (map-get? project-metrics { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    )
    ;; Verify authorization
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    
    ;; Deactivate project
    (map-set project-metrics
      { project-id: project-id }
      (merge project { is-active: false })
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get project metrics
(define-read-only (get-project-metrics (project-id (string-ascii 100)))
  (map-get? project-metrics { project-id: project-id })
)

;; Get historical snapshot
(define-read-only (get-project-snapshot (project-id (string-ascii 100)) (snapshot-id uint))
  (map-get? project-history { project-id: project-id, snapshot-id: snapshot-id })
)

;; Get vulnerability record
(define-read-only (get-vulnerability (project-id (string-ascii 100)) (vuln-id uint))
  (map-get? vulnerability-records { project-id: project-id, vuln-id: vuln-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-projects: (var-get total-projects-tracked),
    total-vulnerabilities: (var-get total-vulnerabilities-found),
    largest-node-modules: (var-get largest-node-modules-size),
    most-vulnerable: (var-get most-vulnerable-project)
  }
)

;; Calculate bloat ratio (package size / code size)
(define-read-only (get-bloat-ratio (project-id (string-ascii 100)))
  (match (map-get? project-metrics { project-id: project-id })
    project (ok (calculate-bloat-ratio (get package-size-mb project) (get actual-code-lines project)))
    ERR-PROJECT-NOT-FOUND
  )
)

;; Get snapshot count
(define-read-only (get-snapshot-count (project-id (string-ascii 100)))
  (match (map-get? project-snapshot-counter { project-id: project-id })
    counter (ok (get count counter))
    ERR-PROJECT-NOT-FOUND
  )
)

;; Private Functions

;; Calculate bloat ratio helper
(define-private (calculate-bloat-ratio (package-size uint) (code-lines uint))
  (if (is-eq code-lines u0)
    u0
    (/ (* package-size u1000) code-lines)
  )
)

;; Check and trigger alerts
(define-private (check-and-trigger-alerts 
  (project-id (string-ascii 100))
  (size uint)
  (dep-count uint)
  (vuln-count uint)
)
  (begin
    ;; Size alert
    (if (> size BLOAT-WARNING-THRESHOLD)
      (map-set bloat-alerts
        { project-id: project-id, alert-id: u1 }
        {
          alert-type: "SIZE_EXCEEDED",
          triggered-at: stacks-block-height,
          metric-value: size
        }
      )
      true
    )
    
    ;; Dependency count alert
    (if (> dep-count DEPENDENCY-COUNT-WARNING)
      (map-set bloat-alerts
        { project-id: project-id, alert-id: u2 }
        {
          alert-type: "DEPENDENCY_COUNT_HIGH",
          triggered-at: stacks-block-height,
          metric-value: dep-count
        }
      )
      true
    )
    
    ;; Vulnerability alert
    (if (> vuln-count VULNERABILITY-CRITICAL-THRESHOLD)
      (map-set bloat-alerts
        { project-id: project-id, alert-id: u3 }
        {
          alert-type: "CRITICAL_VULNERABILITIES",
          triggered-at: stacks-block-height,
          metric-value: vuln-count
        }
      )
      true
    )
    
    (ok true)
  )
)

