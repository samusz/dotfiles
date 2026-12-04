#!/usr/bin/env bb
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
