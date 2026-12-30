package p01p; typedef struct packed {logic [2:0] k; logic signed [4:0] v;} kv; endpackage
module p01a import p01p::*;(input logic signed [9:0] a, input logic [3:0] b, input kv c [0:2], output logic [11:0] y, output kv z [2:0], output logic f); assign y = a + $signed({1'b0,b}); always_comb begin foreach (z[i]) begin z[i] = c[2-i]; z[i].v = z[i].v - 1; end f = c[1].v < 0; end endmodule
module p01l(input logic [1:0] a, b, output logic [2:0] s); assign s = a + b; endmodule
module p01 import p01p::*;(input logic clk, input logic signed [4:0] a, input logic [7:0] b, input kv [2:0] k, output logic [15:0] y, output logic [23:0] zz, output logic [2:0] f, output logic [15:0] s, output logic signed [15:0] ext);
 kv ci [3:0], zo [0:2]; always_comb begin for (int i=0;i<3;i++) ci[i+1] = k[i]; ci[0] = '0; end logic [3:0] hi; assign y[15:12] = hi; struct packed {logic [1:0] p; kv q; } st;
 p01a u(.a(a), .b(b), .c(ci[3:1]), .y({hi, y[7:0]}), .z(zo), .f(st.p[1])); assign y[11:8] = 4'(zo[1].k); assign zz = {zo[0], zo[1], zo[2]}; assign st.p[0] = b[0]; assign st.q = zo[0]; assign f = {st.p, st.q.v[4]};
 p01l ua [3:0](.a(b), .b({4{b[1:0]}}), .s(s[11:0])); assign s[15:12] = '1; always_ff @(posedge clk) ext <= {a} + a; endmodule
