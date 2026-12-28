(define (problem vineyard-p4-instance)
  (:domain hillside_vineyard_harvest_p4)
  (:objects
    cellar-yard wash-station valley-plot north-terrace south-terrace fermentation-hall junction - location
    r-n1 r-s1 r-v1 r-v2 - vineyard-row
    c1 c2 c3 c4 - crate
    nebbiolo barbera dolcetto moscato - variety
    t1 t2 t3 t4 - tank
    p1 p2 - picker
    h-tracked - tracked-hauler
    h-wheeled - wheeled-hauler
    tr1 tr2 - trailer
    n0 n1 n2 n3 - num
  )
  (:init
    ;; Numeri successivi per il conteggio del carico sui rimorchi
    (next n0 n1)
    (next n1 n2)
    (next n2 n3)

    ;; Topologia bidirezionale
    ;; Piste piane (flat tracks)
    (flat-track-connected cellar-yard wash-station)
    (flat-track-connected wash-station cellar-yard)
    (flat-track-connected wash-station junction)
    (flat-track-connected junction wash-station)
    (flat-track-connected junction valley-plot)
    (flat-track-connected valley-plot junction)
    (flat-track-connected junction fermentation-hall)
    (flat-track-connected fermentation-hall junction)

    ;; Piste ripide (steep tracks: solo picker e tracked-hauler)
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

    ;; Filari (uno per varietà, nessuno al cellar-yard)
    (vineyard-row-at r-n1 north-terrace)
    (vineyard-row-variety r-n1 nebbiolo)

    (vineyard-row-at r-s1 south-terrace)
    (vineyard-row-variety r-s1 barbera)

    (vineyard-row-at r-v1 valley-plot)
    (vineyard-row-variety r-v1 dolcetto)

    (vineyard-row-at r-v2 valley-plot)
    (vineyard-row-variety r-v2 moscato)

    ;; Tank nella Fermentation Hall (nessuno al cellar-yard)
    (tank-at t1 fermentation-hall)
    (tank-at t2 fermentation-hall)
    (tank-at t3 fermentation-hall)
    (tank-at t4 fermentation-hall)

    ;; Casse: tutte al cellar-yard, pulite e vuote
    (crate-at c1 cellar-yard)
    (is-crate-empty c1)
    (is-crate-clean c1)

    (crate-at c2 cellar-yard)
    (is-crate-empty c2)
    (is-crate-clean c2)

    (crate-at c3 cellar-yard)
    (is-crate-empty c3)
    (is-crate-clean c3)

    (crate-at c4 cellar-yard)
    (is-crate-empty c4)
    (is-crate-clean c4)

    ;; Hauler e rimorchi al cellar-yard, entrambi vuoti
    ;; tracked-hauler: capacità rimorchio = 2 (n2)
    ;; wheeled-hauler: capacità rimorchio = 3 (n3 > 2)
    (hauler-at h-tracked cellar-yard)
    (hauler-tows h-tracked tr1)
    (trailer-load tr1 n0)
    (trailer-capacity tr1 n2)

    (hauler-at h-wheeled cellar-yard)
    (hauler-tows h-wheeled tr2)
    (trailer-load tr2 n0)
    (trailer-capacity tr2 n3)

    ;; Due picker: uno al Valley Plot e uno alla North Terrace
    (picker-at p1 valley-plot)
    (picker-at p2 north-terrace)

    (picker-free p1)
    (picker-free p2)
    (hauler-free h-tracked)
    (hauler-free h-wheeled)

    ;; Tutti i filari partono non raccolti
    (vineyard-row-unharvested r-n1)
    (vineyard-row-unharvested r-s1)
    (vineyard-row-unharvested r-v1)
    (vineyard-row-unharvested r-v2)

    ;; Livelli di carico consentiti (sotto la capacità massima)
    ;; tr1 ha capacità n2 -> non è pieno a n0 e n1
    (trailer-not-full tr1 n0)
    (trailer-not-full tr1 n1)
    ;; tr2 ha capacità n3 -> non è pieno a n0, n1, n2
    (trailer-not-full tr2 n0)
    (trailer-not-full tr2 n1)
    (trailer-not-full tr2 n2)
  )

  (:goal (and
    ;; Ricette dei tank
    (tank-contains-variety t1 nebbiolo)
    (tank-contains-variety t2 barbera)
    (tank-contains-variety t2 dolcetto)
    (tank-contains-variety t3 moscato)

    ;; Condizioni finali: hauler e casse pulite al cellar-yard
    (hauler-at h-tracked cellar-yard)
    (hauler-at h-wheeled cellar-yard)
    (crate-at c1 cellar-yard)
    (crate-at c2 cellar-yard)
    (crate-at c3 cellar-yard)
    (crate-at c4 cellar-yard)
    (is-crate-clean c1)
    (is-crate-clean c2)
    (is-crate-clean c3)
    (is-crate-clean c4)
  ))
)