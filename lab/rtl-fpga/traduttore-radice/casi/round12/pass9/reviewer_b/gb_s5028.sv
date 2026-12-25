//C clk=2 rn
module t(input clk, input rn, input [3:0] we, input [2:0] i, j, input [17:0] d, output [3:0] o0, output logic [3:0] o1, output o2, output [39:0] o3, output [3:0] o4);
typedef struct packed { logic [3:0] f0; logic [3:0] f1; } row_t;
logic [1:0][4:0][3:0] m;
wire [2:0] ix = i >= 5 ? '0 : i;
logic [2:0] q; always_ff @(posedge clk) q <= i; 
wire [2:0] jx = j >= 5 ? '0 : j;
always_comb begin for (int k = 0; k < 5; k++) m[0][k] = 0; if (we[(0) % 4]) m[0][3'd4 - ix] = d[(0)*4 % 13 +: 4] ^ 4'(q); end
always_comb begin for (int k = 0; k < 5; k++) m[1][k] = 0; if (we[(1) % 4]) m[1][3'd4 - ix] = d[(1)*4 % 13 +: 4] ^ 4'(q); end
assign o0 = m[0][jx];
always_ff @(posedge clk) o1 <= m[1][jx] ^ m[0][jx];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
