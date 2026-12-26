// M vec2 N=8,12 A=1,3 W=4: if (i + A < N) m[N - 1 - i +: 2]
module c4_43(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 s #(8, 1) u1(clk, rst, i, j, e, d, q[15:0]); s #(.N(12), .A(3)) u2(clk, rst, i, j, e, d, q[31:16]);
endmodule
module s #(parameter N = 4, A = 0)(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output logic [15:0] o); logic [N+1:0] m;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (i + A < N) m[N - 1 - i +: 2] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
endmodule
