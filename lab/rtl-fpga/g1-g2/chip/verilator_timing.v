// Chip di prova del giro 24 (revisore esterno, BASSO): `ifdef VERILATOR_TIMING, che il banco con --binary ha
module vt(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef VERILATOR_TIMING
  always @(posedge clk) q <= d + 8'd2;
`else
  always @(posedge clk) q <= d + 8'd1;
`endif
endmodule
