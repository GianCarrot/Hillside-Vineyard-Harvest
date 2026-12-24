(define (problem vineyard-p1-instance)
  (:domain hillside_vineyard_harvest)

  (:objects
    cellar-yard wash-station valley-plot north-terrace south-terrace fermentation-hall junction - location
    r-n1 r-n2 r-s1 r-s2 r-v1 r-v2 - vineyard-row
    c1 c2 - crate
    nebbiolo barbera dolcetto moscato - variety
    t1 t2 t3 t4 - tank
    p1 - picker
    h1 - tracked-hauler
  )

  (:init
    ;; Bidirectional Topology
    ;; Flat tracks (accessible by all robots)
    (flat-track-connected cellar-yard wash-station)
    (flat-track-connected wash-station cellar-yard)
    (flat-track-connected wash-station junction)
    (flat-track-connected junction wash-station)
    (flat-track-connected junction valley-plot)
    (flat-track-connected valley-plot junction)
    (flat-track-connected junction fermentation-hall)
    (flat-track-connected fermentation-hall junction)

    ;; Steep tracks (accessible only by pickers)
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

    ;; Vineyard rows: location and variety
    (vineyard-row-at r-n1 north-terrace)
    (vineyard-row-variety r-n1 nebbiolo)

    (vineyard-row-at r-n2 north-terrace)
    (vineyard-row-variety r-n2 nebbiolo)

    (vineyard-row-at r-s1 south-terrace)
    (vineyard-row-variety r-s1 barbera)

    (vineyard-row-at r-s2 south-terrace)
    (vineyard-row-variety r-s2 barbera)

    (vineyard-row-at r-v1 valley-plot)
    (vineyard-row-variety r-v1 dolcetto)

    (vineyard-row-at r-v2 valley-plot)
    (vineyard-row-variety r-v2 moscato)

    ;; Tank locations
    (tank-at t1 fermentation-hall)
    (tank-at t2 fermentation-hall)
    (tank-at t3 fermentation-hall)
    (tank-at t4 fermentation-hall)

    ;; Crates: location, empty and clean
    (crate-at c1 cellar-yard)
    (is-crate-empty c1)
    (is-crate-clean c1)

    (crate-at c2 cellar-yard)
    (is-crate-empty c2)
    (is-crate-clean c2)

    ;; Hauler and picker initial locations
    (hauler-at h1 cellar-yard)
    (is-hauler-empty h1)
    (picker-at p1 valley-plot)
  )

  (:goal (and
    ;; Tanks contain the correct varieties
    (tank-contains-variety t1 nebbiolo)
    (tank-contains-variety t2 barbera)
    (tank-contains-variety t2 dolcetto)

    ;; Final locations of robots and crates
    (hauler-at h1 cellar-yard)
    (crate-at c1 cellar-yard)
    (crate-at c2 cellar-yard)
    (is-crate-clean c1)
    (is-crate-clean c2)
  ))
)