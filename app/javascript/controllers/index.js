// app/javascript/controllers/index.js

// Це єдиний коректний спосіб для Importmap-проектів
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
import { application } from "./application"

eagerLoadControllersFrom("controllers", application)