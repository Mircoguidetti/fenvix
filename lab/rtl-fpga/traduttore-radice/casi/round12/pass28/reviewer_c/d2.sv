module q1(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); always_comb begin r = 0; r[7:0] = a ** b; end endmodule
module q2(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); always_comb begin r = 0; r[11:4] = a ** b; end endmodule
module q3(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); assign r = {8'h0, a ** b}; endmodule
module q4(input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); assign r = {a ** b, 8'h0}; endmodule
module q5(input signed [7:0] a, input signed [3:0] b, output logic r); assign r = ^(a ** b); endmodule
module q6(input signed [7:0] a, input signed [3:0] b, output logic r); assign r = (a ** b) == -8'sd1; endmodule
module q7(input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); logic signed [7:0] m[2]; always_comb begin m[0] = a ** b; m[1] = -m[0]; end assign r = m[1]; endmodule
module q8(input clk, input signed [7:0] a, input signed [3:0] b, output logic [15:0] r); always_ff @(posedge clk) r[7:0] <= a ** b; always_ff @(posedge clk) r[15:8] <= a; endmodule
module q9(input signed [7:0] a, input signed [3:0] b, output logic [7:0] r); struct packed {logic signed [3:0] x; logic signed [7:0] y;} s; assign s.x = 0; assign s.y = a ** b; assign r = s.y; endmodule
module q10(input signed [7:0] a, input signed [3:0] b, output logic signed [15:0] r); assign r = 8'(a ** b); endmodule
module q11(input signed [7:0] a, input signed [3:0] b, output logic signed [15:0] r); assign r = $signed({a ** b}); endmodule
module q12(input signed [7:0] a, input signed [3:0] b, input [2:0] i, output logic signed [15:0] r); always_comb begin r = 0; r[i +: 8] = a ** b; end endmodule
module q13(input signed [15:0] a, input signed [3:0] b, output logic signed [31:0] r); always_comb begin r = 0; r[15:0] = a ** b; end endmodule
module q14(input signed [15:0] a, input signed [3:0] b, output logic signed [79:0] r); always_comb begin r = 0; r[47:32] = a ** b; end endmodule
module q15(input signed [15:0] a, input signed [3:0] b, output logic signed [63:0] r); always_comb begin r = 0; r[47:32] = a ** b; end endmodule
module q16(input signed [31:0] a, input signed [3:0] b, output logic signed [63:0] r); assign r = {a ** b, a}; endmodule
