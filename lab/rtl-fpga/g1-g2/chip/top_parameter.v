// round 30: a chip with a parameter that a bench may change
module pm #(parameter [7:0] STEP = 8'd1) (input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= q + d + STEP;
endmodule
