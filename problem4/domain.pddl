(define (domain hillside_vineyard_harvest_p4)

  (:requirements :strips :typing :durative-actions)

  ;; --- 1. TYPE HIERARCHY ---
  (:types
    location                         ;; Nodes in the vineyard map
    vineyard-row                     ;; Rows of vines to be harvested
    crate                            ;; Containers used to collect and transport grapes
    variety                          ;; Grape varieties (e.g., nebbiolo, barbera)
    tank                             ;; Fermentation tanks where grapes are unloaded
    picker                           ;; Workers who harvest grapes
    hauler                           ;; Generic transport vehicle
    tracked-hauler wheeled-hauler - hauler ;; Tracked (flat + steep) vs. wheeled (flat only)
    trailer                          ;; Towed cart capable of carrying multiple crates
    num                              ;; Symbolic integers for discrete trailer load counting
  )

  ;; --- 2. PREDICATES ---
  (:predicates
    ;; Positional predicates
    (picker-at ?p - picker ?l - location)
    (hauler-at ?h - hauler ?l - location)
    (tank-at ?t - tank ?l - location)
    (crate-at ?c - crate ?l - location)
    (vineyard-row-at ?v - vineyard-row ?l - location)

    ;; Static topology predicates
    (flat-track-connected ?l1 - location ?l2 - location)  ;; Navigable by all agents
    (steep-track-connected ?l1 - location ?l2 - location) ;; Navigable only by pickers and tracked-haulers
    (is-wash-station ?l - location)                       ;; Designates a crate sanitization location

    ;; Vineyard-row state predicates (positive inversion used instead of negative preconditions)
    (vineyard-row-harvested ?v - vineyard-row)              ;; True once harvesting completes
    (vineyard-row-unharvested ?v - vineyard-row)            ;; True before harvesting starts
    (vineyard-row-variety ?v - vineyard-row ?var - variety) ;; Links a row to its grape variety

    ;; Crate state predicates (explicit clean/dirty flags avoid negative preconditions)
    (crate-contains-variety ?c - crate ?var - variety)    ;; True if the crate holds grapes of ?var
    (is-crate-empty ?c - crate)                           ;; True if the crate holds no grapes
    (is-crate-clean ?c - crate)                           ;; True if the crate is sanitized and ready for harvest
    (is-crate-dirty ?c - crate)                           ;; True after unloading into a tank until washed

    ;; Tank state predicates
    (tank-contains-variety ?t - tank ?var - variety)      ;; True if ?var grapes have been poured into ?t

    ;; Hauler and trailer state predicates
    (hauler-tows ?h - hauler ?tr - trailer)               ;; Permanent pairing between a hauler and its trailer
    (crate-on-trailer ?c - crate ?tr - trailer)           ;; True if crate ?c is currently loaded on trailer ?tr
    (trailer-load ?tr - trailer ?n - num)                 ;; Current number of crates on trailer ?tr
    (trailer-not-full ?tr - trailer ?n - num)             ;; Positive flag indicating load ?n is below max capacity
    (next ?n1 - num ?n2 - num)                            ;; Successor relation (n2 = n1 + 1)

    ;; Mutex / resource-availability predicates to prevent overlapping actions on the same agent
    (picker-free ?p - picker)
    (hauler-free ?h - hauler)
  )

  ;; --- 3. PICKER DURATIVE ACTIONS ---
  ;; Move a picker along a flat track (duration: 10 time units)
  (:durative-action move-picker-flat
    :parameters (?p - picker ?from - location ?to - location)
    :duration (= ?duration 10)
    :condition (and
      (at start (picker-free ?p))
      (at start (picker-at ?p ?from))
      (over all (flat-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (picker-at ?p ?from)))
      (at end (picker-at ?p ?to))
      (at end (picker-free ?p))
    )
  )

  ;; Move a picker along a steep track (duration: 20 time units)
  (:durative-action move-picker-steep
    :parameters (?p - picker ?from - location ?to - location)
    :duration (= ?duration 20)
    :condition (and
      (at start (picker-free ?p))
      (at start (picker-at ?p ?from))
      (over all (steep-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (picker-at ?p ?from)))
      (at end (picker-at ?p ?to))
      (at end (picker-free ?p))
    )
  )

  ;; Design choice: picker harvests directly into a clean crate resting on a hauler's trailer (duration: 15)
  ;; Both picker and hauler are locked for the entire duration of the harvest
  (:durative-action harvest-vineyard-row-on-trailer
    :parameters (?p - picker ?h - hauler ?tr - trailer ?v - vineyard-row ?l - location ?var - variety ?c - crate)
    :duration (= ?duration 15)
    :condition (and
      (at start (picker-free ?p))
      (at start (hauler-free ?h))
      (over all (picker-at ?p ?l))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (vineyard-row-at ?v ?l))
      (over all (vineyard-row-variety ?v ?var))
      (at start (vineyard-row-unharvested ?v))
      (at start (is-crate-empty ?c))
      (over all (is-crate-clean ?c))
    )
    :effect (and
      (at start (not (picker-free ?p)))
      (at start (not (hauler-free ?h)))
      (at start (not (vineyard-row-unharvested ?v)))
      (at end (vineyard-row-harvested ?v))
      (at end (crate-contains-variety ?c ?var))
      (at end (not (is-crate-empty ?c)))
      (at end (picker-free ?p))
      (at end (hauler-free ?h))
    )
  )

  ;; --- 4. HAULER & TRAILER DURATIVE ACTIONS ---
  ;; Move any hauler (and its towed trailer) along a flat track (duration: 10 time units)
  (:durative-action move-hauler-flat
    :parameters (?h - hauler ?from - location ?to - location)
    :duration (= ?duration 10)
    :condition (and
      (at start (hauler-free ?h))
      (at start (hauler-at ?h ?from))
      (over all (flat-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (hauler-at ?h ?from)))
      (at end (hauler-at ?h ?to))
      (at end (hauler-free ?h))
    )
  )

  ;; Move a tracked-hauler (and its towed trailer) along a steep track (duration: 20 time units)
  (:durative-action move-hauler-steep
    :parameters (?h - tracked-hauler ?from - location ?to - location)
    :duration (= ?duration 20)
    :condition (and
      (at start (hauler-free ?h))
      (at start (hauler-at ?h ?from))
      (over all (steep-track-connected ?from ?to))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (hauler-at ?h ?from)))
      (at end (hauler-at ?h ?to))
      (at end (hauler-free ?h))
    )
  )

  ;; Load a crate from the ground onto a trailer, incrementing discrete load (duration: 5 time units)
  (:durative-action load-crate-onto-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :duration (= ?duration 5)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (at start (crate-at ?c ?l))
      (at start (trailer-load ?tr ?n))
      (over all (next ?n ?n1))
      (over all (trailer-not-full ?tr ?n))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-at ?c ?l)))
      (at start (not (trailer-load ?tr ?n)))
      (at end (crate-on-trailer ?c ?tr))
      (at end (trailer-load ?tr ?n1))
      (at end (hauler-free ?h))
    )
  )

  ;; Unload a crate from a trailer onto the ground, decrementing discrete load (duration: 5 time units)
  (:durative-action unload-crate-from-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :duration (= ?duration 5)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (at start (crate-on-trailer ?c ?tr))
      (at start (trailer-load ?tr ?n1))
      (over all (next ?n ?n1))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-on-trailer ?c ?tr)))
      (at start (not (trailer-load ?tr ?n1)))
      (at end (crate-at ?c ?l))
      (at end (trailer-load ?tr ?n))
      (at end (hauler-free ?h))
    )
  )

  ;; Sanitize an empty, dirty crate while loaded on a trailer at the wash station (duration: 8 time units)
  (:durative-action wash-crate
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location)
    :duration (= ?duration 8)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (is-wash-station ?l))
      (over all (is-crate-empty ?c))
      (at start (is-crate-dirty ?c))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at end (is-crate-clean ?c))
      (at end (not (is-crate-dirty ?c)))
      (at end (hauler-free ?h))
    )
  )

  ;; Design choice: pour grapes into a tank directly from the trailer (duration: 6 time units)
  ;; Leaves the crate empty and dirty so it must be washed before reuse
  (:durative-action unload-crate-into-tank
    :parameters (?h - hauler ?tr - trailer ?c - crate ?t - tank ?l - location ?var - variety)
    :duration (= ?duration 6)
    :condition (and
      (at start (hauler-free ?h))
      (over all (hauler-at ?h ?l))
      (over all (hauler-tows ?h ?tr))
      (over all (crate-on-trailer ?c ?tr))
      (over all (tank-at ?t ?l))
      (at start (crate-contains-variety ?c ?var))
    )
    :effect (and
      (at start (not (hauler-free ?h)))
      (at start (not (crate-contains-variety ?c ?var)))
      (at end (tank-contains-variety ?t ?var))
      (at end (is-crate-empty ?c))
      (at end (not (is-crate-clean ?c)))
      (at end (is-crate-dirty ?c))
      (at end (hauler-free ?h))
    )
  )
)