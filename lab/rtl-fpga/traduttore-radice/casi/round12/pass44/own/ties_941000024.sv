module case_941000024_s0(input x, y, c, input [7:0] d, output logic [7:0] q); always @(negedge c or posedge x) q = c ? 9 : 5; endmodule
module case_941000024_s1(input x, y, c, input [7:0] d, output logic [7:0] q); always @(posedge y or posedge x or posedge c) q = {x, y, c, d[0]}; endmodule
module case_941000024_s2(input x, y, c, input [7:0] d, output logic [7:0] q); always @(negedge x or posedge y) q <= d; endmodule
module case_941000024(input clk, a, b, en, input ck [1], rs [1], input [7:0] d [1], output logic [7:0] q0 [1], output logic [7:0] q1 [1], output logic [7:0] q2 [1], output logic [7:0] q3 [1]);
 wire w0 = a & ~a, w1 = ~(b & ~b), z = 0, o1 = 1; wire [0:0] s; assign s = 1'({b, w0, a, w1} >> 1);
 for (genvar i = 0; i < 1; i++) begin : g0 case_941000024_s0 u(.x(z), .y(en), .c(s[i]), .d(d[i]), .q(q0[i])); end
 case_941000024_s1 u1_0(.x(b), .y(b), .c(clk), .d(d[0]), .q(q1[0]));
 for (genvar i = 0; i < 1; i++) begin : g2 case_941000024_s2 u(.x(rs[0]), .y(1'b0), .c(clk), .d(d[i]), .q(q2[i])); end
 for (genvar i = 0; i < 1; i++) begin : h always @(s[i] or posedge z) q3[i] = 5; end
endmodule
