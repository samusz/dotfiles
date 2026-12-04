#!/usr/bin/env bb
(ns waybar-dnd
  (:require [cheshire.core :as json]
            [clojure.java.io :as io]
            [clojure.java.shell :as sh]
            [clojure.string :as str]))

(def state-file (io/file (System/getenv "HOME") ".local/state/niri-dnd"))
(def notify-helper (str (System/getenv "HOME") "/.local/bin/niri-notify.clj"))

(defn dnd? []
  (.exists state-file))

(defn print-status []
  (let [payload (if (dnd?)
                  {:text "󰂛 DND"
                   :tooltip "Notifications en pause — Clic gauche: liste, Clic droit: basculer DND"}
                  {:text "󰂚 Notifs"
                   :tooltip "Notifications actives — Clic gauche: liste notifications, Clic droit: basculer DND"})]
    (println (json/generate-string payload))))

(defn recent-notifications []
  (let [{:keys [exit out]} (sh/sh "journalctl" "--user" "-t" "mako" "-n" "15" "--no-pager" "-o" "cat")
        lines    (when (zero? exit)
                   (->> (str/split-lines out)
                        (remove str/blank?)
                        reverse))]
    (if (seq lines)
      (str/join "\n" lines)
      "Aucune notification récente enregistrée")))

(defn show-list []
  (let [toggle-label "󰂛 Basculer Ne pas déranger (DND)"
        menu-text    (str toggle-label "\n---\n" (recent-notifications) "\n")
        {:keys [exit out]} (sh/sh "wofi" "--dmenu" "--prompt" "Notifications" "--width" "600" "--height" "320"
                                  :in menu-text)
        choice       (when (zero? exit) (str/trim out))]
    (when (= choice toggle-label)
      (sh/sh notify-helper "toggle"))))

(let [[action] *command-line-args*]
  (case (or action "status")
    "status" (print-status)
    "toggle" (sh/sh notify-helper "toggle")
    "list"   (show-list)
    (binding [*out* *err*]
      (println "Usage: waybar-dnd.clj [status|toggle|list]")
      (System/exit 1))))
