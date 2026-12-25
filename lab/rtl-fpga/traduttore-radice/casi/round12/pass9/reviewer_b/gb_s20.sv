//C clk=2 rn
module t(input clk, input rn, input [3:0] we, input [1:0] i, j, input [17:0] d, output [4:0] o0, output logic [4:0] o1, output o2, output [39:0] o3, output [3:0] o4);
typedef struct packed { logic [4:0] f0; logic [4:0] f1; } row_t;
logic [39:0] m;

logic [1:0] q; always_ff @(posedge clk) q <= i;
for (genvar b = 0; b < 2; b++) begin : g always_ff @(posedge clk) if (we[(b) % 4]) m[((2'(i + j))*2+(b)+1)*5-1 -: 5] <= ~m[((2'(i + j))*2+(b)+1)*5-1 -: 5]; end
assign o0 = m[(0)*5+10*(j) +: 5];
always_ff @(posedge clk) o1 <= m[((j)*2+(1)+1)*5-1 -: 5] ^ m[32'(j)*32'd10 + 32'((0)*5) +: 5];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
