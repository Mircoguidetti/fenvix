// M pack N=10,5 A=0,4 W=5signed :  m[4*g + i[1:0]]
module c2_40(input clk, input rst, input signed [4:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 s #(10, 0) u1(clk, rst, i, j, e, d, q[15:0]); s #(.N(5), .A(4)) u2(clk, rst, i, j, e, d, q[31:16]);
endmodule
module s #(parameter N = 4, A = 0)(input clk, input rst, input signed [4:0] i, input [2:0] j, input e, input [3:0] d, output logic [15:0] o); logic [N-1:0][3:0] m;
 always_ff @(posedge clk) begin if (rst) begin m <= 0; end else  m[4*A + i[1:0]] <= d; end
 assign o = 16'(m) ^ 16'(m >> 16) ^ 16'(m >> 32);
endmodule
