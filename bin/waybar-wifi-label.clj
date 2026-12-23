#!/usr/bin/env bb
;; File:        bin/waybar-wifi-label.clj
;; Last update: 2026-12-23
;; Author:      smuszlak
;; License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
;; Changes:     Configuration/script in bin/waybar-wifi-label.clj.

(ns waybar-wifi-label
  (:require [cheshire.core :as json]
            [clojure.java.shell :as sh]
            [clojure.string :as str]))

(let [{:keys [out]} (sh/sh "nmcli" "-t" "-f" "active,ssid" "dev" "wifi")
      ssid (->> (str/split-lines out)
                (filter #(str/starts-with? % "yes:"))
                first
                (#(when % (subs % 4))))]
  (if (str/blank? ssid)
    (println (json/generate-string {:text "⚠ Disconnected" :tooltip "No active Wi-Fi"}))
    (let [label (if (= ssid "Freebox-Samusz") "home" ssid)]
      (println (json/generate-string {:text (str "  " label) :tooltip (str "SSID: " ssid)})))))
