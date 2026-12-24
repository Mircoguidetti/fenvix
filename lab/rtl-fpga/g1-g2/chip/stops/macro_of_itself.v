// A macro defined with itself: only a command-line define of the same name makes it usable; genera.py stops.
`define MOI_A `MOI_A
module moi (input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= d;
endmodule
