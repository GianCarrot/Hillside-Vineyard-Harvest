(define (domain hillside_vineyard_harvest)

  (:requirements :strips :typing :negative-preconditions :equality)

  ;; --- 1. TYPE HIERARCHY ---
  (:types
    location      ;; Nodes in the vineyard map (e.g., cellar, terraces, junction)
    vineyard-row  ;; Rows of vines to be harvested
    crate         ;; Containers used to collect and transport grapes
    variety       ;; Grape varieties (e.g., nebbiolo, barbera)
    tank          ;; Fermentation tanks where grapes are unloaded
    picker        ;; Human/robotic workers who harvest grapes
    hauler        ;; Generic transport vehicle
    tracked-hauler - hauler ;; Specialized hauler capable of traversing steep tracks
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
    (is-wash-station ?l - location)                       ;; Designates a location where crates can be washed

    ;; Vineyard-row state predicates
    (vineyard-row-harvested ?v - vineyard-row)            ;; True once the row has been picked
    (vineyard-row-variety ?v - vineyard-row ?var - variety)   ;; Links a row to its grape variety

    ;; Crate state predicates
    (crate-contains-variety ?c - crate ?var - variety)    ;; True if the crate holds harvested grapes of ?var
    (is-crate-empty ?c - crate)                           ;; True if the crate holds no grapes
    (is-crate-clean ?c - crate)                           ;; True if the crate is sanitized and ready for harvest

    ;; Tank state predicates
    (tank-contains-variety ?t - tank ?var - variety)      ;; True if ?var grapes have been unloaded into ?t

    ;; Hauler state predicates
    (hauler-has-crate ?h - hauler ?c - crate)             ;; True if hauler ?h is currently carrying crate ?c
    (is-hauler-empty ?h - hauler)                         ;; True if hauler ?h is not carrying any crate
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

  ;; Harvest an unharvested vineyard row into an empty, clean crate at the same location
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

  ;; --- 4. HAULER ACTIONS ---
  ;; Move any hauler along a flat track
  (:action move-hauler-flat
    :parameters (?h - hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (flat-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

  ;; Move a tracked-hauler along a steep track
  (:action move-hauler-steep
    :parameters (?h - tracked-hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (steep-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

  ;; Load a crate from the ground onto an empty hauler at the same location
  (:action load-crate-onto-hauler
    :parameters (?h - hauler ?c - crate ?l - location)
    :precondition (and (hauler-at ?h ?l)
                       (crate-at ?c ?l)
                       (is-hauler-empty ?h))
    :effect (and (hauler-has-crate ?h ?c)
                 (not (crate-at ?c ?l))
                 (not (is-hauler-empty ?h)))
  )

  ;; Unload a crate from a hauler onto the ground at the current location
  (:action unload-crate-from-hauler
    :parameters (?h - hauler ?c - crate ?l - location)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-has-crate ?h ?c))
    :effect (and (crate-at ?c ?l)
                 (not (hauler-has-crate ?h ?c))
                 (is-hauler-empty ?h))
  )

  ;; Wash an empty, dirty crate while it is loaded on a hauler at the wash station
  (:action wash-crate
    :parameters (?h - hauler ?c - crate ?l - location)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-has-crate ?h ?c)
                       (is-wash-station ?l)
                       (is-crate-empty ?c)
                       (not (is-crate-clean ?c)))
    :effect (and (is-crate-clean ?c))
  )

  ;; Unload grapes from a crate on a hauler into a fermentation tank (leaves the crate empty and dirty)
  (:action unload-crate-into-tank
    :parameters (?h - hauler ?c - crate ?t - tank ?l - location ?var - variety)
    :precondition (and (hauler-at ?h ?l)
                       (hauler-has-crate ?h ?c)
                       (tank-at ?t ?l)
                       (crate-contains-variety ?c ?var))
    :effect (and (tank-contains-variety ?t ?var)
                 (not (crate-contains-variety ?c ?var))
                 (is-crate-empty ?c)
                 (not (is-crate-clean ?c)))
  )
)