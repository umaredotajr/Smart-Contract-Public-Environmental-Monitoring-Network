;; Groundwater Quality Assessment Contract
;; Tests well water and aquifer health in rural communities

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVALID-WELL (err u401))
(define-constant ERR-INVALID-DATA (err u402))
(define-constant ERR-WELL-EXISTS (err u403))

;; Water quality thresholds (mg/L or appropriate units)
(define-constant SAFE-NITRATE u10)
(define-constant SAFE-LEAD u15)
(define-constant SAFE-ARSENIC u10)
(define-constant SAFE-BACTERIA u0)
(define-constant SAFE-PH-MIN u65)
(define-constant SAFE-PH-MAX u85)

;; Well types
(define-constant WELL-PRIVATE u1)
(define-constant WELL-COMMUNITY u2)
(define-constant WELL-MUNICIPAL u3)
(define-constant WELL-MONITORING u4)

;; Water quality status
(define-constant STATUS-SAFE u1)
(define-constant STATUS-CAUTION u2)
(define-constant STATUS-UNSAFE u3)
(define-constant STATUS-CRITICAL u4)

;; Data Variables
(define-data-var next-well-id uint u1)
(define-data-var total-tests uint u0)
(define-data-var total-advisories uint u0)

;; Data Maps
(define-map water-wells uint {
  latitude: int,
  longitude: int,
  well-type: uint,
  depth-meters: uint,
  owner: principal,
  active: bool,
  created-at: uint,
  last-tested: uint
})

(define-map water-quality-tests uint {
  well-id: uint,
  ph-level: uint,
  nitrate-level: uint,
  lead-level: uint,
  arsenic-level: uint,
  bacteria-count: uint,
  dissolved-oxygen: uint,
  turbidity: uint,
  timestamp: uint,
  tester: principal
})

(define-map well-latest-test uint uint)

(define-map water-advisories uint {
  well-id: uint,
  advisory-type: (string-ascii 50),
  severity: uint,
  message: (string-ascii 200),
  issued-date: uint,
  active: bool
})

(define-map aquifer-zones uint {
  zone-name: (string-ascii 100),
  center-latitude: int,
  center-longitude: int,
  radius-km: uint,
  average-depth: uint,
  well-count: uint
})

;; Public Functions

;; Register a new water well
(define-public (register-water-well
  (latitude int)
  (longitude int)
  (well-type uint)
  (depth-meters uint))
  (let ((well-id (var-get next-well-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= latitude -90000000) (<= latitude 90000000)) ERR-INVALID-DATA)
    (asserts! (and (>= longitude -180000000) (<= longitude 180000000)) ERR-INVALID-DATA)
    (asserts! (and (>= well-type u1) (<= well-type u4)) ERR-INVALID-DATA)
    (asserts! (and (> depth-meters u0) (<= depth-meters u500)) ERR-INVALID-DATA)

    (map-set water-wells well-id {
      latitude: latitude,
      longitude: longitude,
      well-type: well-type,
      depth-meters: depth-meters,
      owner: tx-sender,
      active: true,
      created-at: block-height,
      last-tested: u0
    })

    (var-set next-well-id (+ well-id u1))
    (ok well-id)))

;; Submit water quality test
(define-public (submit-water-test
  (well-id uint)
  (ph-level uint)
  (nitrate-level uint)
  (lead-level uint)
  (arsenic-level uint)
  (bacteria-count uint)
  (dissolved-oxygen uint)
  (turbidity uint)
  (timestamp uint))
  (let (
    (test-id (+ (var-get total-tests) u1))
    (well (unwrap! (map-get? water-wells well-id) ERR-INVALID-WELL))
  )
    (asserts! (get active well) ERR-INVALID-WELL)
    (asserts! (and (>= ph-level u0) (<= ph-level u140)) ERR-INVALID-DATA)
    (asserts! (<= nitrate-level u100) ERR-INVALID-DATA)
    (asserts! (<= lead-level u100) ERR-INVALID-DATA)
    (asserts! (<= arsenic-level u100) ERR-INVALID-DATA)
    (asserts! (<= bacteria-count u10000) ERR-INVALID-DATA)
    (asserts! (<= dissolved-oxygen u20) ERR-INVALID-DATA)
    (asserts! (<= turbidity u100) ERR-INVALID-DATA)

    (map-set water-quality-tests test-id {
      well-id: well-id,
      ph-level: ph-level,
      nitrate-level: nitrate-level,
      lead-level: lead-level,
      arsenic-level: arsenic-level,
      bacteria-count: bacteria-count,
      dissolved-oxygen: dissolved-oxygen,
      turbidity: turbidity,
      timestamp: timestamp,
      tester: tx-sender
    })

    (map-set well-latest-test well-id test-id)
    (var-set total-tests test-id)

    ;; Update well last tested date
    (map-set water-wells well-id
      (merge well { last-tested: timestamp }))

    ;; Check for water quality issues and issue advisories
    (check-water-quality-and-issue-advisory well-id test-id)

    (ok test-id)))

;; Issue water quality advisory
(define-public (issue-water-advisory
  (well-id uint)
  (advisory-type (string-ascii 50))
  (severity uint)
  (message (string-ascii 200)))
  (let (
    (advisory-id (+ (var-get total-advisories) u1))
    (well (unwrap! (map-get? water-wells well-id) ERR-INVALID-WELL))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= severity u1) (<= severity u4)) ERR-INVALID-DATA)

    (map-set water-advisories advisory-id {
      well-id: well-id,
      advisory-type: advisory-type,
      severity: severity,
      message: message,
      issued-date: block-height,
      active: true
    })

    (var-set total-advisories advisory-id)
    (ok advisory-id)))

;; Register aquifer zone
(define-public (register-aquifer-zone
  (zone-id uint)
  (zone-name (string-ascii 100))
  (center-latitude int)
  (center-longitude int)
  (radius-km uint)
  (average-depth uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= center-latitude -90000000) (<= center-latitude 90000000)) ERR-INVALID-DATA)
    (asserts! (and (>= center-longitude -180000000) (<= center-longitude 180000000)) ERR-INVALID-DATA)
    (asserts! (and (> radius-km u0) (<= radius-km u100)) ERR-INVALID-DATA)

    (map-set aquifer-zones zone-id {
      zone-name: zone-name,
      center-latitude: center-latitude,
      center-longitude: center-longitude,
      radius-km: radius-km,
      average-depth: average-depth,
      well-count: u0
    })

    (ok zone-id)))

;; Read-only Functions

;; Get well information
(define-read-only (get-water-well (well-id uint))
  (map-get? water-wells well-id))

;; Get latest water test for well
(define-read-only (get-latest-water-test (well-id uint))
  (match (map-get? well-latest-test well-id)
    test-id (map-get? water-quality-tests test-id)
    none))

;; Get water test by ID
(define-read-only (get-water-test (test-id uint))
  (map-get? water-quality-tests test-id))

;; Get water advisory
(define-read-only (get-water-advisory (advisory-id uint))
  (map-get? water-advisories advisory-id))

;; Get aquifer zone
(define-read-only (get-aquifer-zone (zone-id uint))
  (map-get? aquifer-zones zone-id))

;; Get water quality status
(define-read-only (get-water-quality-status (test-id uint))
  (match (map-get? water-quality-tests test-id)
    test (some (determine-water-quality-status test))
    none))

;; Get well type name
(define-read-only (get-well-type-name (well-type uint))
  (if (is-eq well-type WELL-PRIVATE)
    "PRIVATE"
    (if (is-eq well-type WELL-COMMUNITY)
      "COMMUNITY"
      (if (is-eq well-type WELL-MUNICIPAL)
        "MUNICIPAL"
        "MONITORING"))))

;; Get total wells
(define-read-only (get-total-wells)
  (- (var-get next-well-id) u1))

;; Get total advisories
(define-read-only (get-total-advisories)
  (var-get total-advisories))

;; Private Functions

;; Determine water quality status based on test results
(define-private (determine-water-quality-status (test {
  well-id: uint,
  ph-level: uint,
  nitrate-level: uint,
  lead-level: uint,
  arsenic-level: uint,
  bacteria-count: uint,
  dissolved-oxygen: uint,
  turbidity: uint,
  timestamp: uint,
  tester: principal
}))
  (let (
    (ph-safe (and (>= (get ph-level test) SAFE-PH-MIN) (<= (get ph-level test) SAFE-PH-MAX)))
    (nitrate-safe (<= (get nitrate-level test) SAFE-NITRATE))
    (lead-safe (<= (get lead-level test) SAFE-LEAD))
    (arsenic-safe (<= (get arsenic-level test) SAFE-ARSENIC))
    (bacteria-safe (<= (get bacteria-count test) SAFE-BACTERIA))
  )
    (if (and ph-safe nitrate-safe lead-safe arsenic-safe bacteria-safe)
      STATUS-SAFE
      (if (or (> (get bacteria-count test) u100) (> (get lead-level test) u50) (> (get arsenic-level test) u50))
        STATUS-CRITICAL
        (if (or (not ph-safe) (> (get nitrate-level test) u20))
          STATUS-UNSAFE
          STATUS-CAUTION)))))

;; Check water quality and issue advisory if needed
(define-private (check-water-quality-and-issue-advisory (well-id uint) (test-id uint))
  (let (
    (test (unwrap-panic (map-get? water-quality-tests test-id)))
    (status (determine-water-quality-status test))
  )
    (if (> status STATUS-SAFE)
      (let ((advisory-id (+ (var-get total-advisories) u1)))
        (map-set water-advisories advisory-id {
          well-id: well-id,
          advisory-type: (get-advisory-type status),
          severity: status,
          message: (get-advisory-message status),
          issued-date: block-height,
          active: true
        })
        (var-set total-advisories advisory-id)
        true)
      false)))

;; Get advisory type based on status
(define-private (get-advisory-type (status uint))
  (if (is-eq status STATUS-CAUTION)
    "WATER-QUALITY-CAUTION"
    (if (is-eq status STATUS-UNSAFE)
      "WATER-UNSAFE-FOR-CONSUMPTION"
      "CRITICAL-WATER-CONTAMINATION")))

;; Get advisory message based on status
(define-private (get-advisory-message (status uint))
  (if (is-eq status STATUS-CAUTION)
    "Water quality parameters are outside normal ranges. Consider additional testing."
    (if (is-eq status STATUS-UNSAFE)
      "Water is unsafe for consumption. Use alternative water source."
      "Critical contamination detected. Immediate action required.")))
