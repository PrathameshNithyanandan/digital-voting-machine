`timescale 1ns/1ps
module tb;
  reg [1:0] V1 = 2'b01, V2 = 2'b10, V3 = 2'b11, V4 = 2'b10;
  wire [2:0] countA, countB, countC;
  wire [1:0] winner;
  digital_voting_machine uut(.V1(V1), .V2(V2), .V3(V3), .V4(V4), .countA(countA), .countB(countB), .countC(countC), .winner(winner));
  initial begin
    #10;
    $display("A=%0d B=%0d C=%0d Winner=%b", countA, countB, countC, winner);
    $finish;
  end
endmodule
