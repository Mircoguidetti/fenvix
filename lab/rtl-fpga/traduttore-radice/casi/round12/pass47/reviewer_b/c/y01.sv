module y01_s(input logic [7:0] x, input logic e, input signed [5:0] g, output logic [3:0] o, inout wire [1:0] b); assign o = x[7:4] ^ x[3:0] ^ {4{e}} ^ 4'(g >>> 2); assign b = e ? x[1:0] : 2'bzz; endmodule
module y01(input logic [3:0] a, input logic signed [3:0] s, input logic h, output logic [7:0] q0, q1, output logic [2:0] q2, output wire [3:0] n, output logic [1:0] t);
  wire [7:0] w; assign q0 = w; y01_s u0(.x(a), .e(h), .g(s), .o(w), .b(n[1:0])); y01_s u1(.x({a, a}), .e(), .g({s}), .o({q1[0], q1[1], q1[2], q1[3]}), .b(n[3:2])); assign q1[7:4] = '1;
  y01_s u2(.x(8'(s)), .e(~h), .g(6'(a)), .o({t[0], q2}), .b(n[1:0])), u3(.x(a * a), .e(1'b1), .g(s * 2), .o(), .b()); assign t[1] = u3.o[1];
endmodule
