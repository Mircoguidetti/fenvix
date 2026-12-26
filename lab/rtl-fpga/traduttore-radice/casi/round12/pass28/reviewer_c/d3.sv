module w5_0(input signed [4:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[4:0] = a ** b; end endmodule
module w5_1(input signed [4:0] a, input signed [3:0] b, input clk, c, output logic [12:0] r); always_ff @(posedge clk) begin if (c) r[4:0] <= a ** b; r[12:5] <= a; end endmodule
module w5_2(input signed [4:0] a, input signed [3:0] b, output logic [5:0] r); assign r = {1'b0, a ** b}; endmodule
module w5_3(input signed [4:0] a, input signed [3:0] b, output logic [4:0] r); assign r = a ** b; endmodule
module w31_0(input signed [30:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[30:0] = a ** b; end endmodule
module w31_1(input signed [30:0] a, input signed [3:0] b, input clk, c, output logic [38:0] r); always_ff @(posedge clk) begin if (c) r[30:0] <= a ** b; r[38:31] <= a; end endmodule
module w31_2(input signed [30:0] a, input signed [3:0] b, output logic [31:0] r); assign r = {1'b0, a ** b}; endmodule
module w31_3(input signed [30:0] a, input signed [3:0] b, output logic [30:0] r); assign r = a ** b; endmodule
module w32_0(input signed [31:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[31:0] = a ** b; end endmodule
module w32_1(input signed [31:0] a, input signed [3:0] b, input clk, c, output logic [39:0] r); always_ff @(posedge clk) begin if (c) r[31:0] <= a ** b; r[39:32] <= a; end endmodule
module w32_2(input signed [31:0] a, input signed [3:0] b, output logic [32:0] r); assign r = {1'b0, a ** b}; endmodule
module w32_3(input signed [31:0] a, input signed [3:0] b, output logic [31:0] r); assign r = a ** b; endmodule
module w33_0(input signed [32:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[32:0] = a ** b; end endmodule
module w33_1(input signed [32:0] a, input signed [3:0] b, input clk, c, output logic [40:0] r); always_ff @(posedge clk) begin if (c) r[32:0] <= a ** b; r[40:33] <= a; end endmodule
module w33_2(input signed [32:0] a, input signed [3:0] b, output logic [33:0] r); assign r = {1'b0, a ** b}; endmodule
module w33_3(input signed [32:0] a, input signed [3:0] b, output logic [32:0] r); assign r = a ** b; endmodule
module w40_0(input signed [39:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[39:0] = a ** b; end endmodule
module w40_1(input signed [39:0] a, input signed [3:0] b, input clk, c, output logic [47:0] r); always_ff @(posedge clk) begin if (c) r[39:0] <= a ** b; r[47:40] <= a; end endmodule
module w40_2(input signed [39:0] a, input signed [3:0] b, output logic [40:0] r); assign r = {1'b0, a ** b}; endmodule
module w40_3(input signed [39:0] a, input signed [3:0] b, output logic [39:0] r); assign r = a ** b; endmodule
module w64_0(input signed [63:0] a, input signed [3:0] b, output logic [79:0] r); always_comb begin r = 0; r[63:0] = a ** b; end endmodule
module w64_1(input signed [63:0] a, input signed [3:0] b, input clk, c, output logic [71:0] r); always_ff @(posedge clk) begin if (c) r[63:0] <= a ** b; r[71:64] <= a; end endmodule
module w64_2(input signed [63:0] a, input signed [3:0] b, output logic [64:0] r); assign r = {1'b0, a ** b}; endmodule
module w64_3(input signed [63:0] a, input signed [3:0] b, output logic [63:0] r); assign r = a ** b; endmodule
