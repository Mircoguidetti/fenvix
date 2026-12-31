//C f02 clk=2
// convolution engine in a single always_comb with four nested loops over a window
module f02 #(parameter N = 16, K = 3)(input clk, input signed [N+K-2:0][N+K-2:0][7:0] im, input signed [K-1:0][K-1:0][7:0] kr, output logic signed [N-1:0][N-1:0][19:0] o, output logic signed [N/2-1:0][N/2-1:0][19:0] mp);
  logic signed [19:0] s [N][N];
  always_comb for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) begin s[y][x] = '0; for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) s[y][x] += 20'($signed(im[y+i][x+j]) * $signed(kr[i][j])); end
  always_ff @(posedge clk) for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) o[y][x] <= s[y][x] > 0 ? s[y][x] : '0;
  always_comb for (int y = 0; y < N/2; y++) for (int x = 0; x < N/2; x++) begin mp[y][x] = o[2*y][2*x]; for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) if ($signed(o[2*y+i][2*x+j]) > $signed(mp[y][x])) mp[y][x] = o[2*y+i][2*x+j]; end
endmodule
