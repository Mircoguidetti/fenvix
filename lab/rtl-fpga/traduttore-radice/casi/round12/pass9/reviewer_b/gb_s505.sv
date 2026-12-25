//C clk=2,c2=6@1 rn
module t(input clk, input c2, input rn, input [3:0] we, input [2:0] i, j, input [17:0] d, output [3:0] o0, output logic [3:0] o1, output o2, output [79:0] o3, output [3:0] o4);
typedef struct packed { logic [3:0] f0; logic [3:0] f1; logic [3:0] f2; logic [3:0] f3; } row_t;
logic [3:0][4:0][3:0] m;
wire [2:0] ix = i >= 5 ? '0 : i;
logic [2:0] q; always_ff @(posedge clk) q <= i; 
wire [2:0] jx = j >= 5 ? '0 : j;
for (genvar cc = 0; cc < 4; cc++) begin : g always_comb begin for (int k = 0; k < 5; k++) m[cc][k] = 0; if (we[(cc) % 4]) m[cc][ix] = d[(cc)*4 % 13 +: 4] ^ 4'(q); end end
assign o0 = m[0][jx];
always_ff @(posedge clk) o1 <= m[3][jx] ^ m[0][jx];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
