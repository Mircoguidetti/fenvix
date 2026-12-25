// an `ifdef on a macro parameter (round 24: genera.py stopped)
`define OPZ(nome, si, no) `ifdef nome si `else no `endif
module mr(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
