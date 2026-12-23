#!/usr/bin/env bb
;; File:        bin/niri-notify.clj
;; Last update: 2026-12-23
;; Author:      smuszlak
;; License:     CC-BY-NC-4.0 (https://creativecommons.org/licenses/by-nc/4.0/)
;; Changes:     Babashka helper for Niri notification actions.

(ns niri-notify
  (:require [clojure.java.io :as io]
            [clojure.java.shell :as sh]))

(def state-file (io/file (System/getenv "HOME") ".local/state/niri-dnd"))

(defn dnd? []
  (.exists state-file))

(defn notify! [title body]
  (sh/sh "notify-send" "-a" "Niri" title body))

(defn send-msg [title body]
  (when-not (dnd?)
    (notify! title body)))

(defn toggle! []
  (.mkdirs (.getParentFile state-file))
  (if (dnd?)
    (do
      (.delete state-file)
      (notify! "Notifications activées" "Mode Ne pas déranger désactivé"))
    (spit state-file "")))

(let [[cmd & args] *command-line-args*]
  (case (or cmd "send")
    "send"   (send-msg (or (first args) "Niri") (or (second args) ""))
    "toggle" (toggle!)
    (binding [*out* *err*]
      (println "Usage: niri-notify.clj [send <title> <body> | toggle]")
      (System/exit 1))))
