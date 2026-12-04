#!/usr/bin/env bb
(ns waybar-layout
  (:require [cheshire.core :as json]
            [clojure.java.shell :as sh]
            [clojure.string :as str]))

(let [[action] *command-line-args*]
  (when (= action "next")
    (sh/sh "niri" "msg" "action" "switch-layout" "next"))
  (let [{:keys [out]} (sh/sh "niri" "msg" "keyboard-layouts")
        lines       (str/split-lines out)
        active-line (or (first (filter #(re-find #"^\s*\*" %) lines))
                        (first (filter #(re-find #"^\s*-?\s*\d+\s+" %) lines))
                        "")
        low         (str/lower-case active-line)
        [text tip]  (cond
                      (or (str/includes? low "french") (re-find #"\bfr\b" low))
                      ["FR" "Layout: Français (clic pour changer)"]

                      (or (str/includes? low "english") (re-find #"\bus\b" low))
                      ["US" "Layout: English (US) — click to switch"]

                      :else
                      ["KEY" (str/trim active-line)])]
    (println (json/generate-string {:text text :tooltip tip}))))
