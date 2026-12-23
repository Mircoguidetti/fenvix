module real_shortreal(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  shortreal s; localparam shortreal S = 0.1; always @(posedge clk) q <= int'(S * 25.0) + d;
endmodule

