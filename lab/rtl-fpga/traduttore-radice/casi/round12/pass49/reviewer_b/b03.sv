//C clk=2 rst_n
module pe #(parameter A = 8, W = 24) (input clk, rst_n, en, load, input signed [A-1:0] a, input signed [W-1:0] p, input signed [A-1:0] w, output logic signed [A-1:0] ao, wo, output logic signed [W-1:0] po);
 logic signed [A-1:0] wr; always_ff @(posedge clk or negedge rst_n) if (~rst_n) {ao, po, wo, wr} <= '0; else begin if (load) begin wo <= w; wr <= w; end if (en) begin ao <= a; po <= p + a * wr; end end
endmodule
module b03 #(parameter N = 4) (input clk, rst_n, en, load, input signed [N-1:0][7:0] a, input signed [N-1:0][7:0] w, output logic signed [N-1:0][15:0] y, output [N-1:0] sat);
 wire signed [7:0] h [N][N+1]; wire signed [7:0] v [N+1][N]; wire signed [23:0] s [N+1][N]; logic signed [7:0] sk [N][N];
 for (genvar i = 0; i < N; i++) begin : r
  assign h[i][0] = sk[i][i]; assign v[0][i] = w[i]; assign s[0][i] = '0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sk[i] <= '{default: '0}; else if (en) begin sk[i][0] <= a[i]; for (int k = 1; k < N; k++) sk[i][k] <= sk[i][k-1]; end
  for (genvar j = 0; j < N; j++) begin : c pe u(clk, rst_n, en, load, h[i][j], s[i][j], v[i][j], h[i][j+1], v[i+1][j], s[i+1][j]); end
  wire signed [23:0] t = (s[N][i] + 24'sd8) >>> 4; assign sat[i] = t > 32767 || t < -24'sd32768; always_ff @(posedge clk) if (en) y[i] <= sat[i] ? {t[23], {15{~t[23]}}} : t[15:0]; end
endmodule
