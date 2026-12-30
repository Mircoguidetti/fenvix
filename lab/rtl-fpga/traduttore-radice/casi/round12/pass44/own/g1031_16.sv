module t(input clk, rst, ld, clr, b, input [1:0] op, input [3:0] row, col, input [15:0] en, hold, input [15:0][7:0] wd, di, output logic [11:0] o0, output logic [7:0] o1, output logic [15:0][11:0] o2, output logic [15:0] o3);
localparam N = 16;
logic [N-1:0][1:0][N-1:0][7:0] x;
logic [N-1:0][1:0][N-1:0][7:0] xn;
logic [N-1:0][N-1:0][7:0] y;
logic [N-1:0][N-1:0][7:0] yn;
logic [N-1:0][1:0][N-1:0][11:0] s;
logic [N-1:0][1:0][N-1:0][11:0] sn;
logic [N-1:0][N-1:0][0:0] v;
logic [N-1:0][N-1:0][0:0] vn;
function automatic logic [11:0] mac(input logic [11:0] s, input logic [7:0] x, y); logic [11:0] m; m = 12'(x) * 12'(y); mac = s + m; endfunction
function automatic logic [11:0] sat(input logic [11:0] s, input logic [7:0] x, y); logic [12:0] m; m = {1'b0, s} + 13'(x) * 13'(y); if (m[12]) sat = '1; else sat = m[11:0]; endfunction
for (genvar i = 0; i < N; i++) begin : gi for (genvar j = 0; j < N; j++) begin : gj always_ff @(posedge clk) begin if (ld && row == i) x[i][b][j] <= wd[j]; s[i][~b][j] <= s[i][~b][j] + 12'(x[i][~b][j] * y[i][j]); v[i][j] <= en[i] ^ hold[j]; end end end
assign o0 = s[row][~b][col];
always_comb begin o1 = '0; for (int i = 0; i < N; i++) o1 ^= x[i][~b][(N-1)] ^ y[i][(N-1)]; end
for (genvar j = 0; j < N; j++) begin : go assign o2[j] = s[(N-1)][~b][j]; assign o3[j] = v[(N-1)][j]; end
endmodule
