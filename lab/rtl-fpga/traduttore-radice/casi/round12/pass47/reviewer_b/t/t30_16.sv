// array of processing elements that know their place (each one with parameters of its own), a register map by address, neighbours, a partial sum chain
module t30_16_pe #(parameter int R = 0, C = 0, W = 8, AW = 24, parameter logic [15:0] ID = {8'(R), 8'(C)}) (input logic clk, rst_n, input logic cfg_v, input logic [15:0] cfg_a, input logic [15:0] cfg_d, input logic signed [W-1:0] a_i, input logic v_i, input logic signed [AW-1:0] s_i, output logic signed [W-1:0] a_o, output logic v_o, output logic signed [AW-1:0] s_o, output logic zero);
  logic signed [W-1:0] w [4]; logic [1:0] sel; logic en; wire hit = cfg_v && cfg_a[15:4] == ID[11:0]; logic signed [2*W-1:0] p; logic signed [AW:0] t;
  localparam int LAT = (R + C) % 4; logic [3:0] dl;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '{default: '0}; sel <= C[1:0]; en <= 1'b1; end else if (hit) unique case (cfg_a[3:2]) 2'd0: w[cfg_a[1:0]] <= cfg_d[W-1:0]; 2'd1: sel <= cfg_d[1:0]; 2'd2: en <= cfg_d[0]; default: ; endcase
  assign p = a_i * w[sel], t = s_i + p; assign zero = a_i == 0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a_o <= '0; v_o <= 0; s_o <= '0; dl <= '0; end else begin dl <= {dl[2:0], v_i}; v_o <= v_i; a_o <= a_i; if (dl[LAT] | en) s_o <= t[AW] != t[AW-1] ? {t[AW], {(AW-1){~t[AW]}}} : t[AW-1:0]; end
endmodule
module t30_16 #(parameter N = 16, M = 16, W = 8, AW = 24) (input logic clk, rst_n, cfg_v, input logic [15:0] cfg_a, cfg_d, input logic signed [N-1:0][W-1:0] a, input logic [N-1:0] v, output logic signed [M-1:0][AW-1:0] s, output logic [N-1:0] vo, output logic [15:0] nz);
  logic signed [W-1:0] h [N][M+1]; logic hv [N][M+1]; logic signed [AW-1:0] c [N+1][M]; logic [N-1:0][M-1:0] z;
  for (genvar r = 0; r < N; r++) begin : row assign h[r][0] = a[r], hv[r][0] = v[r], vo[r] = hv[r][M]; for (genvar k = 0; k < M; k++) begin : col t30_16_pe #(.R(r), .C(k), .W(W), .AW(AW)) u (.clk, .rst_n, .cfg_v, .cfg_a, .cfg_d, .a_i(h[r][k]), .v_i(hv[r][k]), .s_i(c[r][k]), .a_o(h[r][k+1]), .v_o(hv[r][k+1]), .s_o(c[r+1][k]), .zero(z[r][k])); end end
  for (genvar k = 0; k < M; k++) assign c[0][k] = '0, s[k] = c[N][k]; always_comb nz = 16'($countones(z));
endmodule
