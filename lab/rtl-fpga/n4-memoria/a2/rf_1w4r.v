// N4, prova A2: banco dei registri del core FNX-W (ISA.md §1: 2.048 registri, V 16 bit + C 1 bit = 17 bit),
// 4 letture per ciclo (LUT legge 4 registri), 1 scrittura per ciclo (solo la pipeline; i valori della rete entrano
// come istruzione, come in Manticore). 4 copie da 1 lettura e 1 scrittura; lettura sincrona (registro d'uscita),
// la lettura non vede la scrittura dello stesso ciclo (vale il vecchio valore).
module copia_1r1w #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_1w4r (
  input clk, input we, input [10:0] wa, input [16:0] wd,
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  copia_1r1w c0 (clk, we, wa, wd, ra0, rd0);
  copia_1r1w c1 (clk, we, wa, wd, ra1, rd1);
  copia_1r1w c2 (clk, we, wa, wd, ra2, rd2);
  copia_1r1w c3 (clk, we, wa, wd, ra3, rd3);
endmodule
