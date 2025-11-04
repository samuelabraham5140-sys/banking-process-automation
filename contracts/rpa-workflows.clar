(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))

(define-map workflows
  { workflow-id: uint }
  {
    bank-client: principal,
    workflow-name: (string-ascii 100),
    process-type: (string-ascii 100),
    bot-deployed: bool,
    automation-status: (string-ascii 50),
    created-at: uint
  }
)

(define-map bot-performance
  { workflow-id: uint, measurement-period: uint }
  {
    tasks-completed: uint,
    error-rate: uint,
    time-saved-minutes: uint,
    measured-at: uint
  }
)

(define-map workflow-analysis
  { workflow-id: uint }
  {
    manual-steps-identified: uint,
    automation-opportunity-score: uint,
    complexity-level: (string-ascii 50),
    analyzed-at: uint
  }
)

(define-data-var workflow-counter uint u0)

(define-public (create-workflow (client principal) (name (string-ascii 100)) (process (string-ascii 100)))
  (let
    (
      (new-id (+ (var-get workflow-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set workflows
      { workflow-id: new-id }
      {
        bank-client: client,
        workflow-name: name,
        process-type: process,
        bot-deployed: false,
        automation-status: "analyzing",
        created-at: stacks-block-height
      }
    )
    (var-set workflow-counter new-id)
    (ok new-id)
  )
)

(define-public (record-workflow-analysis (workflow-id uint) (manual-steps uint) (opportunity-score uint) (complexity (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set workflow-analysis
      { workflow-id: workflow-id }
      {
        manual-steps-identified: manual-steps,
        automation-opportunity-score: opportunity-score,
        complexity-level: complexity,
        analyzed-at: stacks-block-height
      }
    ))
  )
)

(define-public (deploy-bot (workflow-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? workflows { workflow-id: workflow-id })
      workflow (ok (map-set workflows
        { workflow-id: workflow-id }
        (merge workflow { bot-deployed: true, automation-status: "active" })
      ))
      err-not-found
    )
  )
)

(define-public (record-performance (workflow-id uint) (period uint) (tasks uint) (errors uint) (time-saved uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set bot-performance
      { workflow-id: workflow-id, measurement-period: period }
      {
        tasks-completed: tasks,
        error-rate: errors,
        time-saved-minutes: time-saved,
        measured-at: stacks-block-height
      }
    ))
  )
)

(define-public (update-automation-status (workflow-id uint) (new-status (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? workflows { workflow-id: workflow-id })
      workflow (ok (map-set workflows
        { workflow-id: workflow-id }
        (merge workflow { automation-status: new-status })
      ))
      err-not-found
    )
  )
)

(define-read-only (get-workflow (workflow-id uint))
  (map-get? workflows { workflow-id: workflow-id })
)

(define-read-only (get-workflow-analysis (workflow-id uint))
  (map-get? workflow-analysis { workflow-id: workflow-id })
)

(define-read-only (get-bot-performance (workflow-id uint) (period uint))
  (map-get? bot-performance { workflow-id: workflow-id, measurement-period: period })
)

(define-read-only (get-workflow-count)
  (ok (var-get workflow-counter))
)
