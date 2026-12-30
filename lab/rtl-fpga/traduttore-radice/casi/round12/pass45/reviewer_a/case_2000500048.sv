module case_2000500048_s0(input x, y, c, input [7:0] d, output logic [7:0] q); always @(negedge y or c) if (y) q <= 1; else q <= d; endmodule
module case_2000500048_s1(input x, y, c, input [7:0] d, output logic [7:0] q); initial q = 7; always @(negedge c or posedge x or negedge y) q <= d; endmodule
module case_2000500048_s2(input x, y, c, input [7:0] d, output logic [7:0] q); initial q = 7; always @(c or negedge x or negedge y) if (!c) q = 3; else q = q + d; endmodule
module case_2000500048_s3(input x, y, c, input [7:0] d, output logic [7:0] q); always @(negedge y or negedge x iff c) begin q[3:0] <= 6; if (c) q[7:4] <= d[3:0]; end endmodule
module case_2000500048_s4(input x, y, c, input [7:0] d, output logic [7:0] q); initial q = 7; always @(posedge c) begin q[3:0] = 6; if (c) q[7:4] = d[3:0]; end endmodule
module case_2000500048_s6(input x, y, c, input [7:0] d, output logic [7:0] q); always @(posedge y or posedge c) case ({x,y}) 0: q = 4; 1: q = d; default: q = 9; endcase endmodule
module case_2000500048(input clk, clk2, a, b, input [7:0] d, output logic [7:0] q0 [1], output logic [7:0] q1 [1], output logic [7:0] q2 [1], output logic [7:0] q3 [1], output logic [7:0] q4 [1], output logic [7:0] q5 [1], output logic [7:0] q6 [1], output logic [7:0] q7 [1]);
 wire g = clk & a, w0 = a & ~a, w1 = clk | ~clk, z = 0, o1 = 1, n0 = clk & ~clk, n1 = ~(clk2 & w0); logic r0, r1 = 1, l0; wire [1:0] v; struct packed {logic x, y;} st;
 always_ff @(posedge clk) begin r0 <= a; r1 <= r0 & b; end always_latch if (!clk) l0 = b;
 assign v = {a, w1}; assign st = '{x: b, y: z};
 wire [0:0] s; assign s = 1'({l0, a, clk});
 for (genvar i = 0; i < 1; i++) begin : g0 case_2000500048_s0 u(.x(n1), .y(o1), .c(o1), .d(d ^ i), .q(q0[i])); end
 for (genvar i = 0; i < 1; i++) begin : g1 case_2000500048_s1 u(.x(st.y), .y(n1), .c(b), .d(d ^ i), .q(q1[i])); end
 for (genvar i = 0; i < 1; i++) begin : g2 case_2000500048_s2 u(.x(r0), .y(r0), .c(r0), .d(d ^ i), .q(q2[i])); end
 for (genvar i = 0; i < 1; i++) begin : g3 case_2000500048_s3 u(.x(st.y), .y(g), .c(s[i]), .d(d ^ i), .q(q3[i])); end
 for (genvar i = 0; i < 1; i++) begin : g4 case_2000500048_s4 u(.x(b), .y(st.y), .c(v[1]), .d(d ^ i), .q(q4[i])); end
 for (genvar i = 0; i < 1; i++) begin : g5 wire x, y, c; assign x = o1; assign y = clk2; assign c = w0; logic [7:0] q; always @(negedge c) case ({x,y}) 0: q = 4; 1: q = d; default: q = 9; endcase assign q5[i] = q; end
 for (genvar i = 0; i < 1; i++) begin : g6 case_2000500048_s6 u(.x(v[0]), .y(n0), .c(clk), .d(d ^ i), .q(q6[i])); end
 for (genvar i = 0; i < 1; i++) begin : g7 wire x, y, c; assign x = g; assign y = s[i]; assign c = z; logic [7:0] q; initial q = 7; always @(y or c iff y) begin q[3:0] = 6; if (c) q[7:4] = d[3:0]; end assign q7[i] = q; end
endmodule

