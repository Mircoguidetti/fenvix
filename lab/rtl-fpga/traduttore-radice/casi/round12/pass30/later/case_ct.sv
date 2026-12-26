module a1(input signed [7:0] a, output reg [1:0] y); always @* case (a >>> 1) 8'd0: y = 0; 8'hff: y = 1; 8'h7f: y = 2; default: y = 3; endcase endmodule
module a2(input signed [7:0] a, output reg [1:0] y); always @* case (a) 9'h1ff: y = 0; 9'h0ff: y = 1; default: y = 3; endcase endmodule
module a3(input signed [7:0] a, b, output reg [1:0] y); always @* case (a % b) 8'd0: y = 0; 8'd1: y = 1; default: y = 3; endcase endmodule
module a4(input signed [7:0] a, b, output reg [1:0] y); always @* case (a) b / 8'sd3: y = 0; 8'd1: y = 1; default: y = 3; endcase endmodule
module a5(input signed [7:0] a, b, output reg [1:0] y); always @* case (1'b1) (a >>> 1) == b: y = 0; a < b: y = 1; default: y = 3; endcase endmodule
module a6(input signed [7:0] a, b, output reg [1:0] y); always @* casez (a >>> 2) 8'b1???????: y = 0; 8'd1: y = 1; default: y = 3; endcase endmodule
module a7(input signed [3:0] a, b, output reg [1:0] y); always @* case (a >>> 1) -4'sd1: y = 0; 4'sd1: y = 1; default: y = 3; endcase endmodule
module a8(input signed [3:0] a, input [1:0] s, output reg [1:0] y); always @* case (a >>> s) -1: y = 0; 1: y = 1; default: y = 3; endcase endmodule
