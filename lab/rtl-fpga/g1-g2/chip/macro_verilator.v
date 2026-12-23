// Chip di prova di G1 (revisore esterno del giro 19, MEDIO): un ramo per Verilator e uno per gli altri. Il convertitore
// non ha `VERILATOR`: genera.py gliela dà, così il guscio prende il ramo del chip in Verilator (q = d + 1).
module mv(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef VERILATOR
  always @(posedge clk) q <= d + 8'h01;
`else
  always @(posedge clk) q <= d + 8'h02;
`endif
endmodule
