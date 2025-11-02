import express from 'express';
import fs from 'fs';
import { exec } from 'child_process';
import cors from 'cors';
import path from 'path';

const app = express();
app.use(cors());
app.use(express.json());

// Resolve the path to the directory containing the Verilog design.
const VERILOG_DIR = path.resolve('verilog');

// In‑memory store for vote codes. Once four votes are received a simulation is run.
let votes = [];

// Helper to convert a two‑bit binary string into a Verilog 2'b literal.
function toVec(v) {
  return `2'b${v}`;
}

/**
 * POST /vote
 * Body: { vote: '01' | '10' | '11' }
 * Records a vote, and when four have been collected, runs the Verilog simulation.
 */
app.post('/vote', (req, res) => {
  const { vote } = req.body || {};
  // Validate vote. Only three candidates are valid (01=A, 10=B, 11=C).
  if (!vote || !['01', '10', '11'].includes(vote)) {
    return res.status(400).json({ message: "Invalid vote. Use '01','10','11'." });
  }
  // Do not accept more than four votes per round.
  if (votes.length >= 4) {
    return res.status(409).json({ message: 'Voting closed. Please wait for results.' });
  }
  votes.push(vote);
  // If fewer than four votes, return acknowledgement.
  if (votes.length < 4) {
    return res.json({ message: `Vote ${votes.length}/4 recorded.` });
  }
  // Exactly four votes collected – generate testbench and run simulation.
  const [v1, v2, v3, v4] = votes;
  const tbContent = `\`timescale 1ns/1ps\n` +
    'module tb;\n' +
    `  reg [1:0] V1 = ${toVec(v1)}, V2 = ${toVec(v2)}, V3 = ${toVec(v3)}, V4 = ${toVec(v4)};\n` +
    '  wire [2:0] countA, countB, countC;\n' +
    '  wire [1:0] winner;\n' +
    '  digital_voting_machine uut(.V1(V1), .V2(V2), .V3(V3), .V4(V4), .countA(countA), .countB(countB), .countC(countC), .winner(winner));\n' +
    '  initial begin\n' +
    '    #10;\n' +
    '    $display("A=%0d B=%0d C=%0d Winner=%b", countA, countB, countC, winner);\n' +
    '    $finish;\n' +
    '  end\n' +
    'endmodule\n';

  // Write the auto‑generated testbench to disk.
  const tbPath = path.join(VERILOG_DIR, 'testbench_auto.v');
  fs.writeFileSync(tbPath, tbContent);

  // Construct command to compile and run the simulation inside the verilog folder.
  const cmd = `cd "${VERILOG_DIR}" && iverilog -o out_sim digital_voting_machine.v testbench_auto.v && vvp out_sim`;
  // Run simulation with a timeout. Reset votes regardless of outcome.
  exec(cmd, { timeout: 20000 }, (err, stdout, stderr) => {
    votes = [];
    if (err) {
      return res.status(500).json({ message: 'Simulation failed. Check your Verilog installation.', error: stderr || err.message });
    }
    const output = stdout.trim();
    const match = output.match(/A=(\d+)\s+B=(\d+)\s+C=(\d+)\s+Winner=(\d{2})/);
    if (!match) {
      return res.status(500).json({ message: 'Unexpected simulation output.', raw: output });
    }
    const [, a, b, c, winnerBits] = match;
    const winnerMap = { '01': 'A', '10': 'B', '11': 'C', '00': 'Tie' };
    return res.json({
      message: 'Voting completed.',
      result: {
        countA: parseInt(a, 10),
        countB: parseInt(b, 10),
        countC: parseInt(c, 10),
        winnerBits,
        winner: winnerMap[winnerBits] || 'Tie'
      }
    });
  });
});

// Simple health check
app.get('/health', (req, res) => res.json({ ok: true }));

// Start the server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`✅ Backend listening on http://localhost:${PORT}`);
});