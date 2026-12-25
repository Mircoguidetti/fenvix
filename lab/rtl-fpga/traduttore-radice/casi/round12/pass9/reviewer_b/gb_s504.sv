//C clk=2 rn
module t(input clk, input rn, input [3:0] we, input [1:0] i, j, input [17:0] d, output [2:0] o0, output logic [2:0] o1, output o2, output [23:0] o3, output [3:0] o4);
typedef struct packed { logic [2:0] f0; logic [2:0] f1; } row_t;
logic [23:0] m;

logic [1:0] q; always_ff @(posedge clk) q <= i;
always_comb begin for (int k = 0; k < 4; k++) m[(k)*6+(0)*3 +: 3] = 3'(k); if (we[(0) % 4]) m[(i)*6+(0)*3 +: 3] = d[(0)*3 % 13 +: 3] ^ 3'(q); end
always_comb begin for (int k = 0; k < 4; k++) m[(k)*6+(1)*3 +: 3] = 0; if (we[(1) % 4]) m[((i)*2+(1)+1)*3-1 -: 3] = d[(1)*3 % 13 +: 3] ^ 3'(q); end
assign o0 = m[(j)*6+(0)*3 +: 3];
always_ff @(posedge clk) o1 <= m[32'(j)*32'd6 + 32'((1)*3) +: 3] ^ m[32'(j)*32'd6 + 32'((0)*3) +: 3];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
