module real_generate(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam real R = 2.5; generate if (int'(R) == 3) begin : g always @(posedge clk) q <= d; end else begin : h always @(posedge clk) q <= e; end endgenerate
endmodule

