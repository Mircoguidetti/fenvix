//C clk=2 rn
module t(input clk, input rn, input [3:0] we, input [2:0] i, j, input [17:0] d, output [2:0] o0, output logic [2:0] o1, output o2, output [47:0] o3, output [3:0] o4);
typedef struct packed { logic [2:0] f0; logic [2:0] f1; } row_t;
logic [47:0] m;

logic [2:0] q; always_ff @(posedge clk) q <= i;
for (genvar g = 0; g < 8; g++) begin : h for (genvar b = 0; b < 2; b++) begin : g always_ff @(posedge clk) if (we[(b) % 4] && i == g) m[3*((g)*2+(b)) +: 3] <= d[(b)*3 % 13 +: 3] ^ 3'(q); end end
assign o0 = m[(j)*6+(0)*3 +: 3];
always_ff @(posedge clk) o1 <= m[(j)*6+(1)*3 +: 3] ^ m[(j)*6+(0)*3 +: 3];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
