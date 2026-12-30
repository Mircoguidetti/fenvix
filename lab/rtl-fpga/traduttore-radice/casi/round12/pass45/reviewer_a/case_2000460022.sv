module case_2000460022_s0(input x, y, c, input [7:0] d, output logic [7:0] q); always @(negedge x) q = {x, y, c, d[0]}; endmodule
module case_2000460022_s1(input x, y, c, input [7:0] d, output logic [7:0] q); always @(x or c) q = {x, y, c, d[0]}; endmodule
module case_2000460022_s2(input x, y, c, input [7:0] d, output logic [7:0] q); always @(x or posedge c) q = 5; endmodule
module case_2000460022(input clk, a, b, en, input ck [2], rs [2], input [7:0] d [2], output logic [7:0] q0 [2], output logic [7:0] q1 [2], output logic [7:0] q2 [2], output logic [7:0] q3 [2]);
 wire w0 = a & ~a, w1 = ~(b & ~b), z = 0, o1 = 1; wire [1:0] s; assign s = 2'({b, w0, a, w1} >> 1);
 for (genvar i = 0; i < 2; i++) begin : g0 case_2000460022_s0 u(.x(s[i]), .y(o1), .c(clk), .d(d[i]), .q(q0[i])); end
 case_2000460022_s1 u1_0(.x(a), .y(w0), .c(b), .d(d[0]), .q(q1[0])); case_2000460022_s1 u1_1(.x(ck[0]), .y(ck[0]), .c(o1), .d(d[1]), .q(q1[1]));
 for (genvar i = 0; i < 2; i++) begin : g2 case_2000460022_s2 u(.x(s[i]), .y(b), .c(s[i]), .d(d[i]), .q(q2[i])); end
 for (genvar i = 0; i < 2; i++) begin : h always @(posedge ck[i] or posedge w0) q3[i] <= {7'd0, s[i]}; end
endmodule

