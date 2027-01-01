(define (problem vineyard-p4-instance-ros)
  (:domain hillside_vineyard_harvest_p4_ros)
  (:objects
    cellar-yard wash-station valley-plot north-terrace south-terrace fermentation-hall junction - location
    r-n1 r-s1 r-v1 r-v2 - vineyard-row
    c1 c2 c3 c4 - crate
    nebbiolo barbera dolcetto moscato - variety
    t1 t2 t3 t4 - tank
    p1 p2 - picker
    h-tracked h-wheeled - hauler
    tr1 tr2 - trailer
    n0 n1 n2 n3 - num
  )
  (:init
    ;; Successor numbers for trailer load counting
    (next n0 n1)
    (next n1 n2)
    (next n2 n3)

    ;; Bidirectional topology
    ;; Flat tracks
    (flat-track-connected cellar-yard wash-station)
    (flat-track-connected wash-station cellar-yard)
    (flat-track-connected wash-station junction)
    (flat-track-connected junction wash-station)
    (flat-track-connected junction valley-plot)
    (flat-track-connected valley-plot junction)
    (flat-track-connected junction fermentation-hall)
    (flat-track-connected fermentation-hall junction)

    ;; Steep tracks (pickers and tracked-hauler only)
    (steep-track-connected cellar-yard north-terrace)
    (steep-track-connected north-terrace cellar-yard)
    (steep-track-connected north-terrace junction)
    (steep-track-connected junction north-terrace)
    (steep-track-connected junction south-terrace)
    (steep-track-connected south-terrace junction)
    (steep-track-connected south-terrace fermentation-hall)
    (steep-track-connected fermentation-hall south-terrace)

    ;; Wash station
    (is-wash-station wash-station)

    ;; Vineyard rows (one per variety, none at cellar-yard)
    (vineyard-row-at r-n1 north-terrace)
    (vineyard-row-variety r-n1 nebbiolo)

    (vineyard-row-at r-s1 south-terrace)
    (vineyard-row-variety r-s1 barbera)

    (vineyard-row-at r-v1 valley-plot)
    (vineyard-row-variety r-v1 dolcetto)

    (vineyard-row-at r-v2 valley-plot)
    (vineyard-row-variety r-v2 moscato)

    ;; Tanks in the Fermentation Hall
    (tank-at t1 fermentation-hall)
    (tank-at t2 fermentation-hall)
    (tank-at t3 fermentation-hall)
    (tank-at t4 fermentation-hall)

    ;; Crates: all start at cellar-yard, clean and empty
    (crate-at c1 cellar-yard)
    (is-crate-empty c1)
    (is-crate-clean c1)

    (crate-at c2 cellar-yard)
    (is-crate-empty c2)
    (is-crate-clean c2)

    ;; Crates c3 and c4 (if using 4 crates as in PlanSys2 execution)
    (crate-at c3 cellar-yard)
    (is-crate-empty c3)
    (is-crate-clean c3)

    (crate-at c4 cellar-yard)
    (is-crate-empty c4)
    (is-crate-clean c4)

    ;; Capability predicate required by flattened hauler type
    (is-tracked h-tracked)

    ;; Haulers and trailers at cellar-yard, both empty
    ;; tracked-hauler: trailer capacity = 2 (n2)
    ;; wheeled-hauler: trailer capacity = 3 (n3 > 2)
    (hauler-at h-tracked cellar-yard)
    (hauler-tows h-tracked tr1)
    (trailer-load tr1 n0)
    (trailer-capacity tr1 n2)

    (hauler-at h-wheeled cellar-yard)
    (hauler-tows h-wheeled tr2)
    (trailer-load tr2 n0)
    (trailer-capacity tr2 n3)

    ;; Two pickers: one at Valley Plot and one at North Terrace
    (picker-at p1 valley-plot)
    (picker-at p2 north-terrace)

    (picker-free p1)
    (picker-free p2)
    (hauler-free h-tracked)
    (hauler-free h-wheeled)

    ;; All vineyard rows start unharvested
    (vineyard-row-unharvested r-n1)
    (vineyard-row-unharvested r-s1)
    (vineyard-row-unharvested r-v1)
    (vineyard-row-unharvested r-v2)

    ;; Allowed load levels (below maximum capacity)
    ;; tr1 has capacity n2 -> not full at n0 and n1
    (trailer-not-full tr1 n0)
    (trailer-not-full tr1 n1)
    ;; tr2 has capacity n3 -> not full at n0, n1, and n2
    (trailer-not-full tr2 n0)
    (trailer-not-full tr2 n1)
    (trailer-not-full tr2 n2)
  )

  (:goal (and
    ;; Tank recipes
    (tank-contains-variety t1 nebbiolo)
    (tank-contains-variety t2 barbera)
    (tank-contains-variety t2 dolcetto)
    (tank-contains-variety t3 moscato)

    ;; Final conditions: haulers and clean crates at cellar-yard
    (hauler-at h-tracked cellar-yard)
    (hauler-at h-wheeled cellar-yard)
    (crate-at c1 cellar-yard)
    (crate-at c2 cellar-yard)
    (is-crate-clean c1)
    (is-crate-clean c2)
    (crate-at c3 cellar-yard)
    (crate-at c4 cellar-yard)
    (is-crate-clean c3)
    (is-crate-clean c4)
  ))
)