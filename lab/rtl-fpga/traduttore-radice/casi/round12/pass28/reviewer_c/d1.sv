module p1(input signed [3:0] a, input signed [2:0] b, input [7:0] u, output [7:0] r); assign r = u + 8'(a ** b); endmodule
module p2(input signed [7:0] a, input signed [3:0] b, output [3:0] r, output [0:0] s); assign r = a ** b; assign s = a ** b; endmodule
module p3(input clk, input signed [7:0] a, input signed [3:0] b, output logic [3:0] r); logic signed [7:0] m; always_ff @(posedge clk) begin m = a ** b; r <= m; end endmodule
module p4(input signed [15:0] a, input signed [3:0] b, output [3:0] r); wire signed [15:0] t = a ** b; assign r = t[3:0]; endmodule
module p5(input signed [15:0] a, input signed [3:0] b, output [7:0] r); wire signed [15:0] t = a ** b; assign r = t[3:0] ^ t[7:4]; endmodule
module p6(input signed [15:0] a, input signed [3:0] b, output [7:0] r); function automatic logic [3:0] f(input signed [15:0] x, input signed [3:0] y); return x ** y; endfunction assign r = f(a, b); endmodule
module p7(input signed [15:0] a, input signed [3:0] b, output [7:0] r); logic [7:0] m[4]; always_comb for (int k = 0; k < 4; k++) m[k] = a ** b; assign r = m[1][2:0]; endmodule
module p8(input signed [31:0] a, input signed [31:0] b, output [7:0] r); assign r = (a ** b) & 8'h0f; endmodule
module p9(input signed [31:0] a, input signed [31:0] b, input c, output r); assign r = c ? (a ** b) : 0; endmodule
module p10(input signed [63:0] a, input signed [7:0] b, output [31:0] r); assign r = 32'(a ** b); endmodule
module p11(input signed [3:0] a, input signed [3:0] b, output [3:0] r); assign r = {a ** b}; endmodule
module p12(input signed [7:0] a, input signed [3:0] b, output [3:0] r); assign r = 4'(a ** b) + 4'd1; endmodule
module p13(input signed [7:0] a, input signed [3:0] b, output logic r); always_comb if (|(4'(a ** b))) r = 1; else r = 0; endmodule
module p14(input signed [7:0] a, input signed [3:0] b, output logic [1:0] r); always_comb case (2'(a ** b)) 1: r = 1; 3: r = 2; default: r = 0; endcase endmodule
module p15(input signed [7:0] a, input signed [3:0] b, output logic [3:0] r); always_comb begin r = 0; r[2:0] = a ** b; end endmodule
module p16(input signed [7:0] a, input signed [3:0] b, output logic [3:0] r, q); assign {q, r[1:0]} = a ** b; assign r[3:2] = 0; endmodule
module p17(input signed [71:0] a, input signed [3:0] b, output logic [3:0] r); assign r = a ** b; endmodule
