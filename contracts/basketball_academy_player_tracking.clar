;; title: basketball_academy_player_tracking
;; version: 1.0.0
;; summary: Smart contract for Basketball Academy Player Tracking

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-ALREADY-EXISTS u409)

(define-data-var academy-owner principal tx-sender)
(define-data-var total-players uint u0)

(define-map players
  {player-id: uint}
  {
    name: (string-ascii 50),
    position: (string-ascii 20),
    height: uint,
    weight: uint,
    skill-level: uint,
    registered-at: uint,
    active: bool
  }
)

(define-map player-stats
  {player-id: uint}
  {
    games-played: uint,
    points-scored: uint,
    rebounds: uint,
    assists: uint,
    last-updated: uint
  }
)

(define-map attendance
  {player-id: uint, session-id: uint}
  {present: bool, timestamp: uint}
)

(define-map coaches
  {coach-id: uint}
  {name: (string-ascii 50), specialization: (string-ascii 30), active: bool}
)

(define-private (is-academy-owner)
  (is-eq tx-sender (var-get academy-owner))
)

(define-public (register-player (player-id uint) (name (string-ascii 50)) (position (string-ascii 20)) (height uint) (weight uint))
  (begin
    (asserts! (is-academy-owner) (err ERR-UNAUTHORIZED))
    (asserts! (> height u0) (err ERR-INVALID-INPUT))
    (map-set players
      {player-id: player-id}
      {
        name: name,
        position: position,
        height: height,
        weight: weight,
        skill-level: u1,
        registered-at: burn-block-height,
        active: true
      }
    )
    (var-set total-players (+ (var-get total-players) u1))
    (ok player-id)
  )
)

(define-public (update-player-stats (player-id uint) (points uint) (rebounds uint) (assists uint))
  (begin
    (asserts! (is-academy-owner) (err ERR-UNAUTHORIZED))
    (map-set player-stats
      {player-id: player-id}
      {
        games-played: (+ (default-to u0 (get games-played (map-get? player-stats {player-id: player-id}))) u1),
        points-scored: (+ (default-to u0 (get points-scored (map-get? player-stats {player-id: player-id}))) points),
        rebounds: (+ (default-to u0 (get rebounds (map-get? player-stats {player-id: player-id}))) rebounds),
        assists: (+ (default-to u0 (get assists (map-get? player-stats {player-id: player-id}))) assists),
        last-updated: burn-block-height
      }
    )
    (ok true)
  )
)

(define-public (record-attendance (player-id uint) (session-id uint) (present bool))
  (begin
    (asserts! (is-academy-owner) (err ERR-UNAUTHORIZED))
    (map-set attendance
      {player-id: player-id, session-id: session-id}
      {present: present, timestamp: burn-block-height}
    )
    (ok true)
  )
)

(define-public (update-player-skill-level (player-id uint) (new-level uint))
  (begin
    (asserts! (is-academy-owner) (err ERR-UNAUTHORIZED))
    (asserts! (<= new-level u10) (err ERR-INVALID-INPUT))
    (match (map-get? players {player-id: player-id})
      player-data (begin (map-set players {player-id: player-id} (merge player-data {skill-level: new-level})) (ok true))
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-player (player-id uint))
  (begin
    (asserts! (is-academy-owner) (err ERR-UNAUTHORIZED))
    (match (map-get? players {player-id: player-id})
      player-data (begin (map-set players {player-id: player-id} (merge player-data {active: false})) (ok true))
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-player (player-id uint))
  (map-get? players {player-id: player-id})
)

(define-read-only (get-player-stats (player-id uint))
  (map-get? player-stats {player-id: player-id})
)

(define-read-only (get-total-players)
  (ok (var-get total-players))
)
