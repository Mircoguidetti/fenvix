module t(input clk, rst, ld, clr, b, input [1:0] op, input [2:0] row, col, input [4:0] en, hold, input [4:0][3:0] wd, di, output logic [15:0] o0, output logic [3:0] o1, output logic [4:0][15:0] o2, output logic [4:0] o3);
localparam N = 5;
logic [1:0][N-1:0][N-1:0][3:0] x;
logic [1:0][N-1:0][N-1:0][3:0] xn;
logic [N-1:0][N-1:0][3:0] y;
logic [N-1:0][N-1:0][3:0] yn;
logic [1:0][N-1:0][N-1:0][15:0] s;
logic [1:0][N-1:0][N-1:0][15:0] sn;
logic [N-1:0][N-1:0][0:0] v;
logic [N-1:0][N-1:0][0:0] vn;
function automatic logic [15:0] mac(input logic [15:0] s, input logic [3:0] x, y); mac = s + 16'(x * y); endfunction
function automatic logic [15:0] sat(input logic [15:0] s, input logic [3:0] x, y); logic [16:0] m; m = {1'b0, s} + 17'(x); return m[16] ? '1 : m[15:0]; endfunction
always_ff @(posedge clk) begin for (int j = 0; j < N; j++) for (int i = 0; i < N; i++) begin if (!rst) begin s[b][i][j] <= '0; v[i][j] <= 0; end else begin if (j > col) break; if (en[i]) y[i][j] <= i == 0 ? di[j] : y[(i+N-1)%N][j]; if (v[i][j] && x[b][i][j][0]) v[i][j] <= 0; else v[i][j] <= j == 0 ? en[i] : v[i][(j+N-1)%N]; if (clr) s[b][i][j] <= '0; else if (en[i] && !hold[j]) s[b][i][j] <= s[b][i][j] + 16'(x[b][i][j]); end end  end
assign o0 = row < N && col < N ? s[b][row][col] : '0;
always_comb begin o1 = '0; for (int i = 0; i < N; i++) o1 ^= x[b][i][(N-1)] ^ y[i][(N-1)]; end
for (genvar j = 0; j < N; j++) begin : go assign o2[j] = s[b][(N-1)][j]; assign o3[j] = v[(N-1)][j]; end
endmodule
