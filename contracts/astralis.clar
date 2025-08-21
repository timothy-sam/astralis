;; Title: Astralis Protocol - Multi-Layered Yield & Governance Engine
;;
;; Vision:
;; Astralis pioneers a new era of decentralized wealth management by
;; fusing adaptive staking incentives, transparent governance, and
;; security-first architecture into a unified protocol.
;;
;; Core Proposition:
;; - Progressive staking tiers designed for both retail and institutional
;;   participants.
;; - Intelligent lock-based multipliers that reward long-term conviction.
;; - A robust governance framework enabling on-chain community-led policy
;;   evolution.
;; - Multi-dimensional risk management through cooldown withdrawals and
;;   emergency suspension controls.
;;
;; With Bitcoin-level settlement guarantees via Stacks, Astralis empowers
;; capital efficiency while ensuring sustainability, fairness, and security.
;;

;; TOKEN DEFINITIONS
(define-fungible-token ANALYTICS-TOKEN u0)

;; CONSTANTS & ERROR HANDLING
(define-constant CONTRACT-OWNER tx-sender)

(define-constant ERR-NOT-AUTHORIZED (err u1000))
(define-constant ERR-INVALID-PROTOCOL (err u1001))
(define-constant ERR-INVALID-AMOUNT (err u1002))
(define-constant ERR-INSUFFICIENT-STX (err u1003))
(define-constant ERR-COOLDOWN-ACTIVE (err u1004))
(define-constant ERR-NO-STAKE (err u1005))
(define-constant ERR-BELOW-MINIMUM (err u1006))
(define-constant ERR-PAUSED (err u1007))

;; STATE VARIABLES
(define-data-var contract-paused bool false)
(define-data-var emergency-mode bool false)
(define-data-var stx-pool uint u0)

;; Reward & economic parameters
(define-data-var base-reward-rate uint u500) ;; 5% APY baseline (100 = 1%)
(define-data-var bonus-rate uint u100) ;; Additional 1% lock bonus
(define-data-var minimum-stake uint u1000000) ;; Threshold for participation
(define-data-var cooldown-period uint u1440) ;; 24h cooldown (in blocks)

;; Governance
(define-data-var proposal-count uint u0)

;; DATA MAPS

;; Governance Proposal Registry
(define-map Proposals
  { proposal-id: uint }
  {
    creator: principal,
    description: (string-utf8 256),
    start-block: uint,
    end-block: uint,
    executed: bool,
    votes-for: uint,
    votes-against: uint,
    minimum-votes: uint,
  }
)

;; User Portfolio / Risk Metrics
(define-map UserPositions
  principal
  {
    total-collateral: uint,
    total-debt: uint,
    health-factor: uint,
    last-updated: uint,
    stx-staked: uint,
    analytics-tokens: uint,
    voting-power: uint,
    tier-level: uint,
    rewards-multiplier: uint,
  }
)

;; Active Stake Tracking
(define-map StakingPositions
  principal
  {
    amount: uint,
    start-block: uint,
    last-claim: uint,
    lock-period: uint,
    cooldown-start: (optional uint),
    accumulated-rewards: uint,
  }
)

;; Tier Registry
(define-map TierLevels
  uint
  {
    minimum-stake: uint,
    reward-multiplier: uint,
    features-enabled: (list 10 bool),
  }
)

;; PUBLIC FUNCTIONS - CORE OPERATIONS

;; Initialize reward tiers with predefined multipliers
(define-public (initialize-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Tier 1 - Foundation
    (map-set TierLevels u1 {
      minimum-stake: u1000000,
      reward-multiplier: u100,
      features-enabled: (list true false false false false false false false false false),
    })

    ;; Tier 2 - Growth
    (map-set TierLevels u2 {
      minimum-stake: u5000000,
      reward-multiplier: u150,
      features-enabled: (list true true true false false false false false false false),
    })

    ;; Tier 3 - Zenith
    (map-set TierLevels u3 {
      minimum-stake: u10000000,
      reward-multiplier: u200,
      features-enabled: (list true true true true true false false false false false),
    })

    (ok true)
  )
)

;; Stake STX into the protocol with optional lock-up
(define-public (stake-stx
    (amount uint)
    (lock-period uint)
  )
  (let ((current-position (default-to {
      total-collateral: u0,
      total-debt: u0,
      health-factor: u0,
      last-updated: u0,
      stx-staked: u0,
      analytics-tokens: u0,
      voting-power: u0,
      tier-level: u0,
      rewards-multiplier: u100,
    }
      (map-get? UserPositions tx-sender)
    )))
    (asserts! (is-valid-lock-period lock-period) ERR-INVALID-PROTOCOL)
    (asserts! (not (var-get contract-paused)) ERR-PAUSED)
    (asserts! (>= amount (var-get minimum-stake)) ERR-BELOW-MINIMUM)

    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    (let (
        (new-total-stake (+ (get stx-staked current-position) amount))
        (tier-info (get-tier-info new-total-stake))
        (lock-multiplier (calculate-lock-multiplier lock-period))
      )
      (map-set StakingPositions tx-sender {
        amount: amount,
        start-block: stacks-block-height,
        last-claim: stacks-block-height,
        lock-period: lock-period,
        cooldown-start: none,
        accumulated-rewards: u0,
      })

      (map-set UserPositions tx-sender
        (merge current-position {
          stx-staked: new-total-stake,
          tier-level: (get tier-level tier-info),
          rewards-multiplier: (* (get reward-multiplier tier-info) lock-multiplier),
        })
      )

      (var-set stx-pool (+ (var-get stx-pool) amount))
      (ok true)
    )
  )
)

;; Initiate secure cooldown for unstaking
(define-public (initiate-unstake (amount uint))
  (let (
      (staking-position (unwrap! (map-get? StakingPositions tx-sender) ERR-NO-STAKE))
      (current-amount (get amount staking-position))
    )
    (asserts! (>= current-amount amount) ERR-INSUFFICIENT-STX)
    (asserts! (is-none (get cooldown-start staking-position)) ERR-COOLDOWN-ACTIVE)

    (map-set StakingPositions tx-sender
      (merge staking-position { cooldown-start: (some stacks-block-height) })
    )
    (ok true)
  )
)

;; Finalize withdrawal after cooldown expiry
(define-public (complete-unstake)
  (let (
      (staking-position (unwrap! (map-get? StakingPositions tx-sender) ERR-NO-STAKE))
      (cooldown-start (unwrap! (get cooldown-start staking-position) ERR-NOT-AUTHORIZED))
    )
    (asserts!
      (>= (- stacks-block-height cooldown-start) (var-get cooldown-period))
      ERR-COOLDOWN-ACTIVE
    )
    (try! (as-contract (stx-transfer? (get amount staking-position) tx-sender tx-sender)))
    (map-delete StakingPositions tx-sender)
    (ok true)
  )
)

;; GOVERNANCE MODULE

;; Submit a governance proposal
(define-public (create-proposal
    (description (string-utf8 256))
    (voting-period uint)
  )
  (let (
      (user-position (unwrap! (map-get? UserPositions tx-sender) ERR-NOT-AUTHORIZED))
      (proposal-id (+ (var-get proposal-count) u1))
    )
    (asserts! (>= (get voting-power user-position) u1000000) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-description description) ERR-INVALID-PROTOCOL)
    (asserts! (is-valid-voting-period voting-period) ERR-INVALID-PROTOCOL)

    (map-set Proposals { proposal-id: proposal-id } {
      creator: tx-sender,
      description: description,
      start-block: stacks-block-height,
      end-block: (+ stacks-block-height voting-period),
      executed: false,
      votes-for: u0,
      votes-against: u0,
      minimum-votes: u1000000,
    })

    (var-set proposal-count proposal-id)
    (ok proposal-id)
  )
)

;; Cast weighted vote on a governance proposal
(define-public (vote-on-proposal
    (proposal-id uint)
    (vote-for bool)
  )
  (let (
      (proposal (unwrap! (map-get? Proposals { proposal-id: proposal-id })
        ERR-INVALID-PROTOCOL
      ))
      (user-position (unwrap! (map-get? UserPositions tx-sender) ERR-NOT-AUTHORIZED))
      (voting-power (get voting-power user-position))
      (max-proposal-id (var-get proposal-count))
    )
    (asserts! (< stacks-block-height (get end-block proposal)) ERR-NOT-AUTHORIZED)
    (asserts! (and (> proposal-id u0) (<= proposal-id max-proposal-id))
      ERR-INVALID-PROTOCOL
    )

    (map-set Proposals { proposal-id: proposal-id }
      (merge proposal {
        votes-for: (if vote-for
          (+ (get votes-for proposal) voting-power)
          (get votes-for proposal)
        ),
        votes-against: (if vote-for
          (get votes-against proposal)
          (+ (get votes-against proposal) voting-power)
        ),
      })
    )
    (ok true)
  )
)

;; EMERGENCY CONTROLS

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)

;; READ-ONLY QUERIES
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)
(define-read-only (get-stx-pool)
  (ok (var-get stx-pool))
)
(define-read-only (get-proposal-count)
  (ok (var-get proposal-count))
)

;; PRIVATE HELPERS

;; Tier classification
(define-private (get-tier-info (stake-amount uint))
  (if (>= stake-amount u10000000)
    {
      tier-level: u3,
      reward-multiplier: u200,
    }
    (if (>= stake-amount u5000000)
      {
        tier-level: u2,
        reward-multiplier: u150,
      }
      {
        tier-level: u1,
        reward-multiplier: u100,
      }
    )
  )
)

;; Time-lock multiplier
(define-private (calculate-lock-multiplier (lock-period uint))
  (if (>= lock-period u8640)
    u150
    (if (>= lock-period u4320)
      u125
      u100
    )
  )
)

;; Reward computation
(define-private (calculate-rewards
    (user principal)
    (blocks uint)
  )
  (let (
      (staking-position (unwrap! (map-get? StakingPositions user) u0))
      (user-position (unwrap! (map-get? UserPositions user) u0))
      (stake-amount (get amount staking-position))
      (base-rate (var-get base-reward-rate))
      (multiplier (get rewards-multiplier user-position))
    )
    (/ (* (* (* stake-amount base-rate) multiplier) blocks) u14400000)
  )
)

;; Validators
(define-private (is-valid-description (desc (string-utf8 256)))
  (and (>= (len desc) u10) (<= (len desc) u256))
)

(define-private (is-valid-lock-period (lock-period uint))
  (or
    (is-eq lock-period u0)
    (is-eq lock-period u4320)
    (is-eq lock-period u8640)
  )
)

(define-private (is-valid-voting-period (period uint))
  (and (>= period u100) (<= period u2880))
)
