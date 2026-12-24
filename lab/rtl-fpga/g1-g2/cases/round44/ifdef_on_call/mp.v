// an `ifdef on a name pasted to a macro parameter (round 25: genera.py stopped)
`define OPZ(n, si, no) `ifdef USA_``n si `else no `endif
module mp(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
