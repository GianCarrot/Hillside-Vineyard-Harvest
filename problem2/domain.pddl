(define (domain hillside_vineyard_harvest_p2)

  (:requirements :strips :typing :negative-preconditions :equality)

  (:types
    location
    vineyard-row
    crate
    variety
    tank
    picker
    hauler
    tracked-hauler wheeled-hauler - hauler
    trailer
    num
  )

  (:predicates
    ;; Positional predicates
    (picker-at ?p - picker ?l - location)
    (hauler-at ?h - hauler ?l - location)
    (tank-at ?t - tank ?l - location)
    (crate-at ?c - crate ?l - location)
    (vineyard-row-at ?v - vineyard-row ?l - location)

    ;; Static topology predicates
    (flat-track-connected ?l1 - location ?l2 - location)
    (steep-track-connected ?l1 - location ?l2 - location)
    (is-wash-station ?l - location)

    ;; Vineyard-row state predicates
    (vineyard-row-harvested ?v - vineyard-row)
    (vineyard-row-variety ?v - vineyard-row ?var - variety)

    ;; Crate state predicates
    (crate-contains-variety ?c - crate ?var - variety)
    (is-crate-empty ?c - crate)
    (is-crate-clean ?c - crate)

    ;; Tank state predicates
    (tank-contains-variety ?t - tank ?var - variety)

    ;; Hauler & Trailer predicates
    (hauler-tows ?h - hauler ?tr - trailer)
    (crate-on-trailer ?c - crate ?tr - trailer)
    (trailer-load ?tr - trailer ?n - num)
    (trailer-capacity ?tr - trailer ?max - num)
    (next ?n1 - num ?n2 - num)
  )

  ;; Picker actions
  (:action move-picker-flat
    :parameters (?p - picker ?from - location ?to - location)
    :precondition (and (picker-at ?p ?from)
                       (flat-track-connected ?from ?to))
    :effect (and (picker-at ?p ?to)
                 (not (picker-at ?p ?from)))
  )

  (:action move-picker-steep
    :parameters (?p - picker ?from - location ?to - location)
    :precondition (and (picker-at ?p ?from)
                       (steep-track-connected ?from ?to))
    :effect (and (picker-at ?p ?to)
                 (not (picker-at ?p ?from)))
  )

  ;; Design choice: picker harvests into a crate placed on the ground at ?l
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

  ;; Hauler actions (trailer moves automatically with its towing hauler)
  (:action move-hauler-flat
    :parameters (?h - hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (flat-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

  (:action move-hauler-steep
    :parameters (?h - tracked-hauler ?from - location ?to - location)
    :precondition (and (hauler-at ?h ?from)
                       (steep-track-connected ?from ?to))
    :effect (and (hauler-at ?h ?to)
                 (not (hauler-at ?h ?from)))
  )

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

  ;; Design choice: crate is poured into a tank directly from the trailer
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