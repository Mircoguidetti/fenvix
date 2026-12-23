module unique_if_nested(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) if (a) unique if (b) q <= 1; else if (c[0]) q <= 2; else q <= 3; else unique0 if (c[1]) q <= 4; else if (c[2]) case (i) 0: q <= 5; default: q <= 6; endcase else if (c[3]) q <= 7;
endmodule
