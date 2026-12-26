// M pack N=6,8 A=0,1 W=5: if (i <= A + 3) m[i >> A]
module c2_73(input clk, input rst, input [4:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 s #(6, 0) u1(clk, rst, i, j, e, d, q[15:0]); s #(.N(8), .A(1)) u2(clk, rst, i, j, e, d, q[31:16]);
endmodule
module s #(parameter N = 4, A = 0)(input clk, input rst, input [4:0] i, input [2:0] j, input e, input [3:0] d, output logic [15:0] o); logic [N-1:0][3:0] m;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else if (i <= A + 3) m[i >> A] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
endmodule
