//--- c1
module t(input clk, input signed [8:0] i9s, input [31:0] i32u, input [15:0] i16u, input [1:0] i2u, output reg [2:0] q4); always @(posedge clk) case (i9s) i32u: q4 <= 1; (i16u + i2u): q4 <= 2; 4'sh0: q4 <= 3; default: q4 <= 4; endcase endmodule
//--- c2
module t(input clk, input signed [30:0] i31s, output [6:0] n, output o); assign n = $countones((i31s >= ('1))); assign o = i31s >= '1; endmodule
//--- c3
module t(input clk, input signed [30:0] i31s, input signed [5:0] i6s, input [6:0] i7u, input [2:0] i3u, output o, output [5:0] p, output [9:0] q); assign o = (i7u * i3u) > (i6s <<< i31s); assign p = i6s <<< i31s; assign q = i7u * i3u; endmodule
//--- c4
module t(input clk, input signed [30:0] i31s, input signed [5:0] i6s, input [6:0] i7u, input [2:0] i3u, output o, output [5:0] p); assign o = i7u > (i6s << i31s[2:0]); assign p = i6s <<< i31s[0]; endmodule
//--- c5
module t(input clk, input signed [8:0] a, input [3:0] b, input signed [3:0] c, output reg [2:0] q); always @* case (a) b: q = 1; c: q = 2; 4'sh8: q=3; default: q = 0; endcase endmodule
//--- c6
module t(input clk, input signed [8:0] a, input signed [3:0] b, input signed [3:0] c, output reg [2:0] q); always @* case (a) b: q = 1; c+3'sd1: q = 2; -4'sh7: q=3; default: q = 0; endcase endmodule
