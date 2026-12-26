// M arr N=4,16 A=1,3 W=4: if (i >= A && i < N) m[i + 1]
module c4_83(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output [31:0] q);
 s #(4, 1) u1(clk, rst, i, j, e, d, q[15:0]); s #(.N(16), .A(3)) u2(clk, rst, i, j, e, d, q[31:16]);
endmodule
module s #(parameter N = 4, A = 0)(input clk, input rst, input [3:0] i, input [2:0] j, input e, input [3:0] d, output logic [15:0] o); logic [3:0] m [N];
 always_ff @(posedge clk) begin if (rst) begin for (int k = 0; k < N; k++) m[k] <= 0; end else if (i >= A && i < N) m[i + 1] <= d; end
 always_comb begin o = 0; for (int k = 0; k < N; k++) o ^= 16'(m[k]) << ((k*3) % 13); end
endmodule
