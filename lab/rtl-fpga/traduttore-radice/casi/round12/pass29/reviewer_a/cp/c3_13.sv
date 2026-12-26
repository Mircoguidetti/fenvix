// M pack N=8,12 A=2,0 W=3signed : if (!(i > 3)) m[N - 1 - i]
module c3_13(input clk, input rst, input signed [2:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 s #(8, 2) u1(clk, rst, i, j, e, d, q[15:0]); s #(.N(12), .A(0)) u2(clk, rst, i, j, e, d, q[31:16]);
endmodule
module s #(parameter N = 4, A = 0)(input clk, input rst, input signed [2:0] i, input [2:0] j, input e, input [3:0] d, output logic [15:0] o); logic [N-1:0][3:0] m;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (!(i > 3)) m[N - 1 - i] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
endmodule
