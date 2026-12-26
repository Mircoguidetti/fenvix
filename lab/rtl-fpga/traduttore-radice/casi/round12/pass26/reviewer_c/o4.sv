module o4p #(parameter int P [4] = '{1,2,3,4}, parameter type T = logic [3:0])(input clk, input T a, output T y, output [7:0] z); always_ff @(posedge clk) y <= a + T'(P[a[1:0]]); assign z = P[2] + $bits(T); endmodule
module o4(input clk, input [7:0] a, b, output logic [7:0] q, r, s, output logic [3:0] t);
typedef struct packed {logic v; logic [6:0] d;} st; st x, y; o4p #('{4,5,6,7}, st) u(clk, a, x, r); o4p u2(.clk, .a(b[3:0]), .y(t), .z(s)); assign q = x.v ? x.d : '1;
endmodule
