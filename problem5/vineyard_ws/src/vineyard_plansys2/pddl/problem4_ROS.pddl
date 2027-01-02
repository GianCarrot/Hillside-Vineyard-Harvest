(define (problem vineyard-p4-instance-ros)
  (:domain hillside_vineyard_harvest_p4_ros)
  (:objects
    cellar_yard wash_station valley_plot north_terrace south_terrace fermentation_hall - location
    nebbiolo barbera dolcetto moscato - variety
    row_n1 row_n2 row_s1 row_s2 row_v1 row_v2 - vineyard-row
    c1 c2 c3 c4 - crate
    t1 t2 t3 t4 - tank
    p1 p2 - picker
    h_tracked h_wheeled - hauler
    tr_tracked tr_wheeled - trailer
    n0 n1 n2 n3 - num
  )
  (:init
    ;; Wash station
    (is-wash-station wash_station)

    ;; Bidirectional topology
    ;; Flat tracks
    (flat-track-connected cellar_yard wash_station)
    (flat-track-connected wash_station cellar_yard)
    (flat-track-connected wash_station valley_plot)
    (flat-track-connected valley_plot wash_station)
    (flat-track-connected valley_plot fermentation_hall)
    (flat-track-connected fermentation_hall valley_plot)

    ;; Steep tracks (pickers and tracked hauler only)
    (steep-track-connected cellar_yard north_terrace)
    (steep-track-connected north_terrace cellar_yard)
    (steep-track-connected north_terrace valley_plot)
    (steep-track-connected valley_plot north_terrace)
    (steep-track-connected valley_plot south_terrace)
    (steep-track-connected south_terrace valley_plot)
    (steep-track-connected south_terrace fermentation_hall)
    (steep-track-connected fermentation_hall south_terrace)

    ;; Successor numbers for trailer load counting
    (next n0 n1)
    (next n1 n2)
    (next n2 n3)

    ;; Tanks in the Fermentation Hall
    (tank-at t1 fermentation_hall)
    (tank-at t2 fermentation_hall)
    (tank-at t3 fermentation_hall)
    (tank-at t4 fermentation_hall)

    ;; Vineyard rows (6 rows matching commands.txt)
    (vineyard-row-at row_n1 north_terrace)
    (vineyard-row-at row_n2 north_terrace)
    (vineyard-row-variety row_n1 nebbiolo)
    (vineyard-row-variety row_n2 nebbiolo)

    (vineyard-row-at row_s1 south_terrace)
    (vineyard-row-at row_s2 south_terrace)
    (vineyard-row-variety row_s1 barbera)
    (vineyard-row-variety row_s2 barbera)

    (vineyard-row-at row_v1 valley_plot)
    (vineyard-row-at row_v2 valley_plot)
    (vineyard-row-variety row_v1 dolcetto)
    (vineyard-row-variety row_v2 moscato)

    ;; All 6 vineyard rows start unharvested
    (vineyard-row-unharvested row_n1)
    (vineyard-row-unharvested row_n2)
    (vineyard-row-unharvested row_s1)
    (vineyard-row-unharvested row_s2)
    (vineyard-row-unharvested row_v1)
    (vineyard-row-unharvested row_v2)

    ;; Crates: all 4 start at cellar_yard, clean and empty
    (crate-at c1 cellar_yard)
    (crate-at c2 cellar_yard)
    (crate-at c3 cellar_yard)
    (crate-at c4 cellar_yard)
    (is-crate-empty c1)
    (is-crate-empty c2)
    (is-crate-empty c3)
    (is-crate-empty c4)
    (is-crate-clean c1)
    (is-crate-clean c2)
    (is-crate-clean c3)
    (is-crate-clean c4)

    ;; Pickers
    (picker-at p1 valley_plot)
    (picker-at p2 north_terrace)
    (picker-free p1)
    (picker-free p2)

    ;; Haulers and trailers
    (is-tracked h_tracked)
    (hauler-at h_tracked cellar_yard)
    (hauler-at h_wheeled cellar_yard)
    (hauler-free h_tracked)
    (hauler-free h_wheeled)
    (hauler-tows h_tracked tr_tracked)
    (hauler-tows h_wheeled tr_wheeled)

    ;; Trailer loads, capacities, and allowed load levels
    (trailer-load tr_tracked n0)
    (trailer-capacity tr_tracked n2)
    (trailer-not-full tr_tracked n0)
    (trailer-not-full tr_tracked n1)

    (trailer-load tr_wheeled n0)
    (trailer-capacity tr_wheeled n3)
    (trailer-not-full tr_wheeled n0)
    (trailer-not-full tr_wheeled n1)
    (trailer-not-full tr_wheeled n2)
  )

  (:goal (and
    (tank-contains-variety t1 nebbiolo)
    (tank-contains-variety t2 barbera)
    (tank-contains-variety t2 dolcetto)
    (tank-contains-variety t3 moscato)
    (hauler-at h_tracked cellar_yard)
    (hauler-at h_wheeled cellar_yard)
    (crate-at c1 cellar_yard)
    (crate-at c2 cellar_yard)
    (crate-at c3 cellar_yard)
    (crate-at c4 cellar_yard)
    (is-crate-clean c1)
    (is-crate-clean c2)
    (is-crate-clean c3)
    (is-crate-clean c4)
  ))
)