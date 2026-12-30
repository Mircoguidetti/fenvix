module t(input clk, rst, ld, clr, b, input [1:0] op, input [2:0] row, col, input [4:0] en, hold, input [4:0][3:0] wd, di, output logic [19:0] o0, output logic [3:0] o1, output logic [4:0][19:0] o2, output logic [4:0] o3);
localparam N = 5;
logic [N*N*4-1:0] x;
logic [N*N*4-1:0] xn;
logic [3:0] y [N][N];
logic [3:0] yn [N][N];
logic [N-1:0][19:0] s [N];
logic [N-1:0][19:0] sn [N];
logic [N-1:0][N-1:0][0:0] v;
logic [N-1:0][N-1:0][0:0] vn;
function automatic logic [19:0] mac(input logic [19:0] s, input logic [3:0] x, y); return s + 20'(x) * 20'(y); endfunction
function automatic logic [19:0] sat(input logic [19:0] s, input logic [3:0] x, y); logic [20:0] m; m = {1'b0, s} + 21'(x); return m[20] ? '1 : m[19:0]; endfunction
always_ff @(posedge clk) begin for (int k = 0; k < N*N; k++) begin if ((k%N) > col) break; if (ld) x[(((k/N))*N+((k%N)))*4 +: 4] <= wd[(k%N)]; if (y[(k/N)][(k%N)] != 0) s[(k/N)][(k%N)] <= s[(k/N)][(k%N)] - 20'(y[(k/N)][(k%N)]); case (op) 0: s[(k/N)][(k%N)] <= x[(((k/N))*N+((k%N)))*4 +: 4]; 1: s[(k/N)][(k%N)] <= s[(k/N)][(k%N)] + 1; 2: if (v[(k/N)][(k%N)]) y[(k/N)][(k%N)] <= x[(((k/N))*N+((k%N)))*4 +: 4]; default: v[(k/N)][(k%N)] <= ~v[(k/N)][(k%N)]; endcase end  end
assign o0 = row < N && col < N ? s[row][col] : '0;
always_comb begin o1 = '0; for (int i = 0; i < N; i++) o1 ^= x[((i)*N+((N-1)))*4 +: 4] ^ y[i][(N-1)]; end
for (genvar j = 0; j < N; j++) begin : go assign o2[j] = s[(N-1)][j]; assign o3[j] = v[(N-1)][j]; end
endmodule
