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