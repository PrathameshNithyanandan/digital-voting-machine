# Digital Voting Machine Project

This project demonstrates a complete hardware–software voting system built as part of a Computer Organisation & Architecture laboratory. The aim is to show how low–level digital logic can be interfaced with a modern web UI through a simple backend.

## Overview

Four voters cast votes for three candidates (A, B and C) using a web interface. Each vote is encoded as a two–bit code (01 for A, 10 for B and 11 for C). The backend accumulates four votes, generates a Verilog testbench on the fly and runs a gate‑level simulation with Icarus Verilog. The simulation counts the votes using full adders and comparators and returns both the total counts and a two–bit winner code. The frontend displays these results visually.

## File Structure

```
digital_voting_machine_project/
├── backend/
│   ├── server.js          # Node.js/Express backend
│   ├── package.json       # Backend dependencies
│   └── verilog/
│       ├── digital_voting_machine.v  # Verilog modules
│       └── testbench_auto.v (generated at runtime)
└── frontend/
    ├── index.html         # Main voting interface
    ├── processing.html    # Animated processing pipeline
    └── about.html         # System architecture and description
```

## Running the Project

### Backend

Install dependencies and start the backend server (ensure `iverilog` and `vvp` are installed on your system):

```bash
cd backend
npm install
node server.js
```

The server listens on `http://localhost:3000` and exposes a `POST /vote` endpoint. It accumulates four votes, runs the simulation and returns the counts and winner.

### Frontend

The frontend files are static HTML pages. You can open them directly in a browser, or serve them locally with a simple web server. For example:

```bash
cd frontend
python3 -m http.server 8080
```

Then open `http://localhost:8080/index.html` in your browser. The navigation links allow you to explore the voting interface, processing visualisation and about pages.

## Requirements

* Node.js 14+ and npm
* Icarus Verilog (for example, install via Homebrew on macOS: `brew install icarus-verilog`)
* A modern web browser (Chrome, Firefox, Edge)

## Notes

* Each round accepts exactly four votes. After four votes, the backend runs a new simulation and resets the vote counter.
* The Verilog implementation uses full adders, ripple adders and comparators to mimic a simple hardware voting machine.
* The about page includes a static architecture diagram to illustrate the flow of data through the system.