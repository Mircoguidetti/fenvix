module t(input clk, input signed [8:0] a, input [3:0] b, input signed [3:0] c, output reg [2:0] q); always @* case (a) b: q = 1; c: q = 2; 4'sh8: q=3; default: q = 0; endcase endmodule
