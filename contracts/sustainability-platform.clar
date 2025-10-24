(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-data (err u104))

(define-map certification-projects
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 100),
    certification-type: (string-ascii 50),
    target-rating: (string-ascii 20),
    status: (string-ascii 20),
    created-at: uint,
    consultant: principal
  }
)

(define-map material-selections
  { project-id: uint, material-id: uint }
  {
    material-name: (string-ascii 100),
    sustainability-score: uint,
    approved: bool,
    approved-by: principal,
    notes: (string-ascii 200)
  }
)

(define-map performance-verification
  { project-id: uint }
  {
    energy-score: uint,
    water-score: uint,
    materials-score: uint,
    total-score: uint,
    verified: bool,
    verified-at: uint,
    verified-by: principal
  }
)

(define-map consultants
  { consultant: principal }
  { active: bool, projects-count: uint }
)

(define-data-var next-project-id uint u1)
(define-data-var total-projects uint u0)
(define-data-var total-certified uint u0)

(define-public (register-consultant)
  (begin
    (map-set consultants
      { consultant: tx-sender }
      { active: true, projects-count: u0 }
    )
    (ok true)
  )
)

(define-public (create-project (project-name (string-ascii 100)) (certification-type (string-ascii 50)) (target-rating (string-ascii 20)) (consultant principal))
  (let
    (
      (project-id (var-get next-project-id))
      (consultant-info (unwrap! (map-get? consultants { consultant: consultant }) err-not-found))
    )
    (asserts! (get active consultant-info) err-unauthorized)
    (map-set certification-projects
      { project-id: project-id }
      {
        owner: tx-sender,
        project-name: project-name,
        certification-type: certification-type,
        target-rating: target-rating,
        status: "planning",
        created-at: stacks-block-height,
        consultant: consultant
      }
    )
    (map-set consultants
      { consultant: consultant }
      { active: true, projects-count: (+ (get projects-count consultant-info) u1) }
    )
    (var-set next-project-id (+ project-id u1))
    (var-set total-projects (+ (var-get total-projects) u1))
    (ok project-id)
  )
)

(define-public (add-material (project-id uint) (material-id uint) (material-name (string-ascii 100)) (sustainability-score uint) (notes (string-ascii 200)))
  (let
    (
      (project (unwrap! (map-get? certification-projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get consultant project)) err-unauthorized)
    (asserts! (<= sustainability-score u100) err-invalid-data)
    (map-set material-selections
      { project-id: project-id, material-id: material-id }
      {
        material-name: material-name,
        sustainability-score: sustainability-score,
        approved: false,
        approved-by: tx-sender,
        notes: notes
      }
    )
    (ok true)
  )
)

(define-public (verify-performance (project-id uint) (energy-score uint) (water-score uint) (materials-score uint))
  (let
    (
      (project (unwrap! (map-get? certification-projects { project-id: project-id }) err-not-found))
      (total-score (+ (+ energy-score water-score) materials-score))
    )
    (asserts! (is-eq tx-sender (get consultant project)) err-unauthorized)
    (asserts! (<= energy-score u100) err-invalid-data)
    (asserts! (<= water-score u100) err-invalid-data)
    (asserts! (<= materials-score u100) err-invalid-data)
    (map-set performance-verification
      { project-id: project-id }
      {
        energy-score: energy-score,
        water-score: water-score,
        materials-score: materials-score,
        total-score: total-score,
        verified: true,
        verified-at: stacks-block-height,
        verified-by: tx-sender
      }
    )
    (if (>= total-score u240)
      (begin
        (map-set certification-projects
          { project-id: project-id }
          (merge project { status: "certified" })
        )
        (var-set total-certified (+ (var-get total-certified) u1))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-read-only (get-project (project-id uint))
  (ok (map-get? certification-projects { project-id: project-id }))
)

(define-read-only (get-material (project-id uint) (material-id uint))
  (ok (map-get? material-selections { project-id: project-id, material-id: material-id }))
)

(define-read-only (get-performance (project-id uint))
  (ok (map-get? performance-verification { project-id: project-id }))
)

(define-read-only (get-consultant-info (consultant principal))
  (ok (map-get? consultants { consultant: consultant }))
)

(define-read-only (get-total-certified)
  (ok (var-get total-certified))
)

