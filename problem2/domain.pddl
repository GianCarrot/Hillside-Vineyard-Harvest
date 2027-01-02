(define (domain hillside_vineyard_harvest_p2)

  (:requirements :strips :typing :negative-preconditions :equality)

  ;; --- 1. TYPE HIERARCHY ---
  (:types
    location                         ;; Nodes in the vineyard map
    vineyard-row                     ;; Rows of vines to be harvested
    crate                            ;; Containers used to collect and transport grapes
    variety                          ;; Grape varieties (e.g., nebbiolo, barbera)
    tank                             ;; Fermentation tanks where grapes are unloaded
    picker                           ;; Workers who harvest grapes
    hauler                           ;; Generic transport vehicle
    tracked-hauler wheeled-hauler - hauler ;; Tracked (steep+flat) vs. wheeled (flat only)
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
    (flat-track-connected ?l1 - location ?l2 - location)  ;; Accessible by all agents
    (steep-track-connected ?l1 - location ?l2 - location) ;; Accessible only by pickers and tracked-haulers
    (is-wash-station ?l - location)                       ;; Designates a crate sanitization location

    ;; Vineyard-row state predicates
    (vineyard-row-harvested ?v - vineyard-row)              ;; True once the row has been picked
    (vineyard-row-variety ?v - vineyard-row ?var - variety) ;; Links a row to its grape variety

    ;; Crate state predicates
    (crate-contains-variety ?c - crate ?var - variety)    ;; True if the crate holds grapes of ?var
    (is-crate-empty ?c - crate)                           ;; True if the crate holds no grapes
    (is-crate-clean ?c - crate)                           ;; True if the crate is sanitized and ready for harvest

    ;; Tank state predicates
    (tank-contains-variety ?t - tank ?var - variety)      ;; True if ?var grapes have been unloaded into ?t

    ;; Hauler and trailer state predicates
    (hauler-tows ?h - hauler ?tr - trailer)               ;; Permanent pairing between a hauler and its trailer
    (crate-on-trailer ?c - crate ?tr - trailer)           ;; True if crate ?c is currently loaded on trailer ?tr
    (trailer-load ?tr - trailer ?n - num)                 ;; Current number of crates on trailer ?tr
    (trailer-capacity ?tr - trailer ?max - num)           ;; Maximum crate capacity of trailer ?tr
    (next ?n1 - num ?n2 - num)                            ;; Successor relation (n2 = n1 + 1)
  )

  ;; --- 3. PICKER ACTIONS ---
  ;; Move a picker along a flat track between two adjacent locations
  (:action move-picker-flat
    :parameters (?p - picker ?from - location ?to - location)
    :precondition (and (picker-at ?p ?from)
                       (flat-track-connected ?from ?to))
    :effect (and (picker-at ?p ?to)
                 (not (picker-at ?p ?from)))
  )

  ;; Move a picker along a steep track between two adjacent locations
  (:action move-picker-steep
    :parameters (?p - picker ?from - location ?to - location)
    :precondition (and (picker-at ?p ?from)
                       (steep-track-connected ?from ?to))
    :effect (and (picker-at ?p ?to)
                 (not (picker-at ?p ?from)))
  )

  ;; Design choice: picker harvests an unharvested row into a clean, empty crate placed on the ground at ?l
  (:action harvest-vineyard-row
    :parameters (?p - picker ?v - vineyard-row ?l - location ?var - variety ?c - crate)
    :precondition (and (picker-at ?p ?l)
                       (vineyard-row-at ?v ?l)
                       (vineyard-row-variety ?v ?var)
                       (not (vineyard-row-harvested ?v))
                       (crate-at ?c ?l)
                       (is-crate-empty ?c)
                       (is-crate-clean ?c))
    :effect (and (vineyard-row-harvested ?v)
                 (crate-contains-variety ?c ?var)
                 (not (is-crate-empty ?c)))
  )

  ;; --- 4. HAULER & TRAILER ACTIONS ---
  ;; Move any hauler (and its towed trailer) along a flat track
  (:action move-hauler-flat
    :parameters (?h - hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (flat-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

  ;; Move a tracked-hauler (and its towed trailer) along a steep track
  (:action move-hauler-steep
    :parameters (?h - tracked-hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (steep-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

  ;; Load a crate from the ground onto a trailer, incrementing load if below max capacity
  (:action load-crate-onto-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-tows ?h ?tr)
                       (crate-at ?c ?l)
                       (trailer-load ?tr ?n)
                       (next ?n ?n1)
                       ;; Prevent exceeding max capacity: only load if current load != max
                       (not (trailer-capacity ?tr ?n)))
    :effect (and (crate-on-trailer ?c ?tr)
                 (not (crate-at ?c ?l))
                 (not (trailer-load ?tr ?n))
                 (trailer-load ?tr ?n1))
  )

  ;; Unload a crate from a trailer onto the ground, decrementing the trailer load
  (:action unload-crate-from-trailer
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location ?n - num ?n1 - num)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-tows ?h ?tr)
                       (crate-on-trailer ?c ?tr)
                       (trailer-load ?tr ?n1)
                       (next ?n ?n1))
    :effect (and (crate-at ?c ?l)
                 (not (crate-on-trailer ?c ?tr))
                 (not (trailer-load ?tr ?n1))
                 (trailer-load ?tr ?n))
  )

  ;; Wash an empty, dirty crate while loaded on a trailer at the wash station
  (:action wash-crate
    :parameters (?h - hauler ?tr - trailer ?c - crate ?l - location)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-tows ?h ?tr)
                       (crate-on-trailer ?c ?tr)
                       (is-wash-station ?l)
                       (is-crate-empty ?c)
                       (not (is-crate-clean ?c)))
    :effect (and (is-crate-clean ?c))
  )

  ;; Design choice: grapes are poured into a tank directly from the trailer (leaves the crate empty and dirty)
  (:action unload-crate-into-tank
    :parameters (?h - hauler ?tr - trailer ?c - crate ?t - tank ?l - location ?var - variety)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-tows ?h ?tr)
                       (crate-on-trailer ?c ?tr)
                       (tank-at ?t ?l)
                       (crate-contains-variety ?c ?var))
    :effect (and (tank-contains-variety ?t ?var)
                 (not (crate-contains-variety ?c ?var))
                 (is-crate-empty ?c)
                 (not (is-crate-clean ?c)))
  )
)