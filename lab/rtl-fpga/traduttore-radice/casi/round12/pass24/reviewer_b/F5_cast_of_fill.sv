// `W'('1)` with W = 1: it is a number of one bit, worth 1 (IEEE 1800, 6.24.1), and what is wider takes zeros on the left. Verilator takes the cast away and '1 fills everything
module t1 #(parameter int W = 1)(input [7:0] a, output [7:0] y, output bad); assign y = a + W'('1); assign bad = y != 8'(a + 8'd1); endmodule
module mask #(parameter int LANES = 4)(input [7:0] d, output logic [7:0] q); localparam logic [7:0] EN = LANES'('1); assign q = d & EN; endmodule
module t2(input [7:0] a, output [7:0] y4, y1, output bad); mask #(4) u4(a, y4); mask #(1) u1(a, y1); assign bad = y4 != (a & 8'h0f) || y1 != (a & 8'h01); endmodule
module cnt #(parameter int STEP_W = 2)(input clk, rst_n, input en, output logic [7:0] c); always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '0; else if (en) c <= c + STEP_W'('1); endmodule   // + (2**STEP_W - 1)
module t3(input clk, rst_n, input en, output [7:0] c1, c2, output bad); cnt #(1) u(clk, rst_n, en, c1); cnt #(2) v(clk, rst_n, en, c2); reg [7:0] r = 0, s = 0; always @(posedge clk or negedge rst_n) if (!rst_n) {r, s} <= 0; else if (en) begin r <= r + 1; s <= s + 3; end assign bad = r != c1 || s != c2; endmodule
module t4(input [7:0] a, output y, output bad); assign y = a == 1'('1); assign bad = y != (a == 8'd1); endmodule
module t5(input [7:0] a, output [7:0] y, output bad); assign y = a ^ logic'('1); assign bad = y != (a ^ 8'd1); endmodule
module t6(input [7:0] a, output [7:0] y, output bad); assign y = a ^ $unsigned('1); assign bad = y != (a ^ 8'd1); endmodule
module t7(input [7:0] a, output [7:0] y, output bad); assign y = a ^ unsigned'('1); assign bad = y != (a ^ 8'd1); endmodule
module t8(input [7:0] a, output [7:0] y, output bad); typedef logic b_t; assign y = a ^ b_t'('1); assign bad = y != (a ^ 8'd1); endmodule
module t9(input [7:0] a, output [7:0] y, output bad); localparam logic ONE = '1; assign y = a ^ ONE; assign bad = y != (a ^ 8'd1); endmodule
module t10(input [7:0] a, output [15:0] y, output bad); assign y = {a, 1'('1)}; assign bad = y != {a, 1'b1}; endmodule
module t11(input [7:0] a, output [7:0] y, output bad); logic f; assign f = a[0]; always_comb begin y = 0; y = f ? 1'('1) : 8'd4; end assign bad = y != (a[0] ? 1 : 4); endmodule
