module c1(input logic signed [3:0] x, input logic [3:0] y, input logic c, output logic v); always_comb case (((x >>> 2) ** y[0])) (c ? (y + x) : x): v = 1; default: v = 0; endcase endmodule
module c2(input logic signed [3:0] x, input logic [3:0] y, input logic c, output logic v); always_comb case ((x >>> 2)) (c ? (y + x) : x): v = 1; default: v = 0; endcase endmodule
module c3(input logic signed [3:0] x, input logic [3:0] y, input logic c, output logic v); always_comb case (((x >>> 2) ** y[0])) y: v = 1; default: v = 0; endcase endmodule
module c4(input logic signed [3:0] x, input logic [3:0] y, input logic c, output logic v); assign v = ((x >>> 2) ** y[0]) == y; endmodule
module c5(input logic signed [3:0] x, input logic [3:0] y, input logic c, output logic v); always_comb case (((x >>> 2) * y[0])) y: v = 1; default: v = 0; endcase endmodule
module d1(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = ((x >>> 2) ** y[1:0]) == y; endmodule
module d2(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = (x ** y[0]) == y; endmodule
module d3(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = ((x + 4'sd1) ** y[0]) == y; endmodule
module d4(input logic signed [3:0] x, input logic [3:0] y, output logic [7:0] v); assign v = (x ** y[0]) + y; endmodule
module d5(input logic signed [3:0] x, input logic [3:0] y, output logic [7:0] v); assign v = ((x >>> 2) ** y[0]) + y; endmodule
module d6(input logic signed [3:0] x, input logic [3:0] y, output logic [3:0] v); assign v = ((x >>> 2) ** y[0]) + y; endmodule
module d7(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = ((x / 4'sd3) ** y[1:0]) == y; endmodule
module d8(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = ((x % 4'sd3 + 4'sd1) ** y[1:0]) == y; endmodule
module d9(input logic signed [3:0] x, input logic signed [3:0] y, output logic v); assign v = ((x >>> 2) ** y[1:0]) == y; endmodule
module da(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = ((x >>> 0) ** y[1:0]) == y; endmodule
module db(input logic signed [3:0] x, input logic [3:0] y, output logic v); assign v = (((x & 4'sd7) >>> 2) ** y[1:0]) == y; endmodule
