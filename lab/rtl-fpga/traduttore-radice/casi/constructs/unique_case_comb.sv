module unique_case_comb(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [7:0] t; always_comb unique case (i) 0: t = d; 1: t = c; 2: t = 5; 3: t = 6; endcase always @(posedge clk) q <= t;
endmodule
