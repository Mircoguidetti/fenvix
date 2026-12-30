module t(input clk, rst, ld, clr, b, input [1:0] op, input [6:0] row, col, input [127:0] en, hold, input [127:0][7:0] wd, di, output logic [19:0] o0, output logic [7:0] o1, output logic [127:0][19:0] o2, output logic [127:0] o3);
localparam N = 128;
logic [N-1:0][7:0] x [N];
logic [N-1:0][7:0] xn [N];
logic [N-1:0][7:0] y [N];
logic [N-1:0][7:0] yn [N];
logic [N-1:0][19:0] s [N];
logic [N-1:0][19:0] sn [N];
logic [N-1:0][0:0] v [N];
logic [N-1:0][0:0] vn [N];
function automatic logic [19:0] mac(input logic [19:0] s, input logic [7:0] x, y); mac = s + 20'(x * y); endfunction
function automatic logic [19:0] sat(input logic [19:0] s, input logic [7:0] x, y); logic [20:0] m; m = {1'b0, s} + 21'(x) * 21'(y); if (m[20]) sat = '1; else sat = m[19:0]; endfunction
always @* begin sn = s; vn = v; xn = x; yn = y; for (int j = 0; j < N; j++) for (int i = 0; i < N; i++) begin if (j > col) continue; if (yn[i][j] != 0) sn[i][j] = sn[i][j] - 20'(yn[i][j]); if (vn[i][j] && x[i][j][0]) vn[i][j] = 0; else vn[i][j] = j == 0 ? en[i] : v[i][(j+N-1)%N]; sn[i][j] = clr ? '0 : mac(sn[i][j], x[i][j], yn[i][j]); end end
always_ff @(posedge clk) begin s <= sn; v <= vn; x <= xn; y <= yn; end
assign o0 = s[row][col];
always_comb begin o1 = '0; for (int i = 0; i < N; i++) o1 ^= x[i][(N-1)] ^ y[i][(N-1)]; end
for (genvar j = 0; j < N; j++) begin : go assign o2[j] = s[(N-1)][j]; assign o3[j] = v[(N-1)][j]; end
endmodule

