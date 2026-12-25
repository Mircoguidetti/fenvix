//C clk=2,c2=6@1 rn
module t(input clk, input c2, input rn, input [3:0] we, input [2:0] i, j, input [17:0] d, output [0:0] o0, output logic [0:0] o1, output o2, output [14:0] o3, output [3:0] o4);
typedef struct packed { logic [0:0] f0; logic [0:0] f1; logic [0:0] f2; } row_t;
row_t [4:0] m;
wire [2:0] ix = i >= 5 ? '0 : i;
logic [2:0] q; always_ff @(posedge clk) q <= i; 
wire [2:0] jx = j >= 5 ? '0 : j;
always_comb begin for (int k = 0; k < 5; k++) m[k][(0)*1 +: 1] = 1'(k); if (we[(0) % 4]) m[ix][(0)*1 +: 1] = d[(0)*1 % 13 +: 1] ^ 1'(q); end
always_comb begin for (int k = 0; k < 5; k++) m[k][(1)*1 +: 1] = 1'(k); if (we[(1) % 4]) m[ix][(1)*1 +: 1] = d[(1)*1 % 13 +: 1] ^ 1'(q); end
always_comb begin for (int k = 0; k < 5; k++) m[k][(2)*1 +: 1] = 1'(k); if (we[(2) % 4]) m[ix][(2)*1 +: 1] = d[(2)*1 % 13 +: 1] ^ 1'(q); end
assign o0 = m[jx][(0)*1 +: 1];
always_ff @(posedge clk) o1 <= m[jx][(2)*1 +: 1] ^ m[jx][(0)*1 +: 1];
assign o2 = ^m;
assign o3 = m;
assign o4 = 0;
endmodule
