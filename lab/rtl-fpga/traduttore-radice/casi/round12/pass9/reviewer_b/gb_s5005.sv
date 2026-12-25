//C clk=2 rn
module t(input clk, input rn, input [3:0] we, input [0:0] i, j, input [17:0] d, output [2:0] o0, output logic [2:0] o1, output o2, output [17:0] o3, output [3:0] o4);
typedef struct packed { logic [2:0] f0; logic [2:0] f1; logic [2:0] f2; } row_t;
logic [17:0] m;

logic [0:0] q; always_ff @(posedge clk) q <= i;
for (genvar cc = 0; cc < 3; cc++) begin : g always_ff @(negedge clk) if (we[(cc) % 4]) m[((1'(q))*3+(cc)+1)*3-1 -: 3] <= ~m[((1'(q))*3+(cc)+1)*3-1 -: 3]; end
assign o0 = m[3*((j)*3+(0)) +: 3];
always_ff @(posedge clk) o1 <= m[(j)*9+(2)*3 +: 3] ^ m[32'(j)*32'd9 + 32'((0)*3) +: 3];
assign o2 = ^m;
assign o3 = m;
assign o4 = 0;
endmodule
