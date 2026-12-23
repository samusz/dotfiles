#!/usr/bin/env bb
;; File:        bin/waybar-brightness.clj
;; Last update: 2026-12-23
;; Author:      smuszlak
;; License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
;; Changes:     Adjust screen brightness while enforcing a 5% floor.

(ns waybar-brightness
  (:require [cheshire.core :as json]
            [clojure.java.shell :as sh]
            [clojure.string :as str]))

(def min-pct 5)
(def step-pct 5)

(defn brightness-val [cmd]
  (-> (sh/sh "brightnessctl" cmd) :out str/trim parse-long))

(defn current-pct []
  (let [mx  (brightness-val "max")
        cur (brightness-val "get")]
    (Math/round (* 100.0 (/ (double cur) (double mx))))))

(defn set-pct! [pct]
  (let [clamped (-> pct (max min-pct) (min 100))]
    (sh/sh "brightnessctl" "set" (str clamped "%"))))

(let [[action] *command-line-args*]
  (case (or action "status")
    "up"     (set-pct! (+ (current-pct) step-pct))
    "down"   (set-pct! (- (current-pct) step-pct))
    "status" nil
    nil)
  (let [pct  (current-pct)
        icon (cond
               (< pct 35) "󰃞"
               (< pct 70) "󰃟"
               :else      "󰃠")]
    (println (json/generate-string
              {:text    (str icon " " pct "%")
               :tooltip (format "Brightness: %d%% (min %d%%) — Niri keys: Mod+F6 / Mod+F7" pct min-pct)}))))
