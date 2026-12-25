//C clk=2,c2=6@1 rn
module t(input clk, input c2, input rn, input [3:0] we, input [2:0] i, j, input [17:0] d, output [0:0] o0, output logic [0:0] o1, output o2, output [19:0] o3, output [3:0] o4);
typedef struct packed { logic [0:0] f0; logic [0:0] f1; logic [0:0] f2; logic [0:0] f3; } row_t;
logic [19:0] m;
wire [2:0] ix = i >= 5 ? '0 : i;
logic [2:0] q; always_ff @(posedge clk) q <= i; 
wire [2:0] jx = j >= 5 ? '0 : j;
always_ff @(posedge clk) if (we[(0) % 4]) m[{3'd4 - ix, 2'((0)*1)} +: 1] <= ~m[{3'd4 - ix, 2'((0)*1)} +: 1];
always_ff @(posedge clk or negedge rn) if (!rn) begin for (int k = 0; k < 5; k++) m[(1)*1+4*(k) +: 1] <= 0; end else if (we[(1) % 4]) m[(3'd4 - ix)*4+(1)*1 +: 1] <= d[(1)*1 % 13 +: 1] & m[(3'd4 - ix)*4+(1)*1 +: 1];
always_ff @(posedge clk or negedge rn) if (!rn) begin for (int k = 0; k < 5; k++) m[{k, 2'((2)*1)} +: 1] <= 0; end else if (we[(2) % 4]) m[(3'd4 - ix)*4+(2)*1 +: 1] <= d[(2)*1 % 13 +: 1] & m[(3'd4 - ix)*4+(2)*1 +: 1];
always_ff @(posedge clk or negedge rn) if (!rn) begin for (int k = 0; k < 5; k++) m[(k)*4+(3)*1 +: 1] <= 1'(k); end else if (we[(3) % 4]) m[32'(3'd4 - ix)*32'd4 + 32'((3)*1) +: 1] <= ~m[32'(3'd4 - ix)*32'd4 + 32'((3)*1) +: 1];
assign o0 = m[{jx, 2'((0)*1)} +: 1];
always_ff @(posedge clk) o1 <= m[{jx, 2'((3)*1)} +: 1] ^ m[(jx)*4+(0)*1 +: 1];
assign o2 = ^m;
assign o3 = m;
assign o4 = 4'(q);
endmodule
