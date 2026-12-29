module a03pe #(parameter A = 8, S = 24) (input clk, input en, input clr, input signed [A-1:0] a, input signed [A-1:0] w, output logic signed [A-1:0] ao, wo, output logic signed [S-1:0] s);
 logic signed [2*A-1:0] p; logic e1, c1;
 always_ff @(posedge clk) begin e1 <= en; c1 <= clr; if (en) begin ao <= a; wo <= w; p <= a * w; end if (e1) s <= (c1 ? '0 : s) + p; end
endmodule
module a03 #(parameter N = 3) (input clk, input [N-1:0] en, clr, input [N-1:0][7:0] a, w, input [1:0] ra, ca, output logic signed [7:0] q, output logic ov);
 wire signed [7:0] h [N][N+1], v [N+1][N]; wire signed [23:0] s [N][N];
 for (genvar i = 0; i < N; i++) begin : g assign h[i][0] = a[i]; assign v[0][i] = w[i]; for (genvar j = 0; j < N; j++) begin : k a03pe u(clk, en[i], clr[j], h[i][j], v[i][j], h[i][j+1], v[i+1][j], s[i][j]); end end
 logic signed [23:0] x, y; assign x = ra < N && ca < N ? s[ra][ca] : '0; assign y = (x + 24'sd64) >>> 7;
 always_ff @(posedge clk) begin q <= y > 127 ? 8'sd127 : y < -128 ? -8'sd128 : y[7:0]; ov <= y > 127 || y < -128; end
endmodule
