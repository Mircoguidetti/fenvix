module pe #(parameter W = 8, A = 20)(input clk, rst_n, en, ld, input signed [W-1:0] a, w, input signed [A-1:0] pi, output logic signed [W-1:0] ao, wo, output logic signed [A-1:0] po);
 logic signed [W-1:0] wr; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ao <= 0; wr <= 0; po <= 0; wo <= 0; end else if (en) begin ao <= a; wo <= w; if (ld) wr <= w; po <= pi + a * wr; end
endmodule
module c3 #(parameter N = 3)(input clk, rst_n, en, ld, input signed [7:0] a [N], w [N], input [4:0] sh, output logic signed [7:0] y [N], output logic [N-1:0] sat);
 wire signed [7:0] ah [N][N+1], wv [N+1][N]; wire signed [19:0] pv [N+1][N]; logic gck, len; always_latch if (!clk) len = en | ld; assign gck = clk & len;
 for (genvar i = 0; i < N; i++) begin assign ah[i][0] = a[i]; assign wv[0][i] = w[i]; assign pv[0][i] = '0; for (genvar j = 0; j < N; j++) pe u(.clk(gck), .rst_n, .en(1'b1), .ld, .a(ah[i][j]), .w(wv[i][j]), .pi(pv[i][j]), .ao(ah[i][j+1]), .wo(wv[i+1][j]), .po(pv[i+1][j])); end
 always_ff @(posedge clk) for (int j = 0; j < N; j++) begin automatic logic signed [20:0] t = (pv[N][j] + (21'sd1 <<< sh >>> 1)) >>> sh; sat[j] <= !(t inside {[-128:127]}); y[j] <= t > 127 ? 8'sd127 : t < -128 ? -8'sd128 : 8'(t); end
endmodule
