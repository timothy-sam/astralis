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