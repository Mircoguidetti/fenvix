module csa #(parameter W = 32) (input logic [W-1:0] a, b, c, output logic [W-1:0] s, k); assign s = a ^ b ^ c, k = {a[W-2:0] & b[W-2:0] | c[W-2:0] & (a[W-2:0] ^ b[W-2:0]), 1'b0}; endmodule
module lane_t #(parameter W = 16, M = W/2+1, P = 2*W) (input logic clk, sa, sb, input logic [W-1:0] a, b, input logic [P-1:0] c, output logic [P-1:0] y);
  logic [P-1:0] pp [M+1]; logic [W+2:0] bx; logic signed [W:0] ax; assign bx = {{2{sb & b[W-1]}}, b, 1'b0}, ax = $signed({sa & a[W-1], a});
  always_comb for (int i = 0; i < M; i++) case (bx[2*i+:3]) 3'd1, 3'd2: pp[i] = P'(ax) << 2*i; 3'd3: pp[i] = P'(ax) << 2*i+1; 3'd4: pp[i] = -(P'(ax) << 2*i+1); 3'd5, 3'd6: pp[i] = -(P'(ax) << 2*i); default: pp[i] = '0; endcase
  assign pp[M] = c;
  function automatic int cnt(int l); int n = M+1; for (int i = 0; i < l; i++) n = n - n/3; return n; endfunction
  function automatic int lv(); int n = M+1; lv = 0; while (n > 2) begin n = n - n/3; lv++; end endfunction
  localparam LV = lv(); logic [P-1:0] w [LV+1][M+1];
  for (genvar i = 0; i <= M; i++) assign w[0][i] = pp[i];
  for (genvar l = 0; l < LV; l++) begin : gl localparam C = cnt(l), G = C/3;
    for (genvar g = 0; g < G; g++) begin : gg csa #(P) u (.a(w[l][3*g]), .b(w[l][3*g+1]), .c(w[l][3*g+2]), .s(w[l+1][2*g]), .k(w[l+1][2*g+1])); end
    for (genvar r = 3*G; r < C; r++) begin : gr assign w[l+1][r-G] = w[l][r]; end end
  always_ff @(posedge clk) y <= w[LV][0] + w[LV][1];
endmodule

module t #(parameter N = 64) (input logic clk, input logic [N-1:0] sa, input logic [N-1:0] sb, input logic [N-1:0][15:0] a, input logic [N-1:0][15:0] b, input logic [N-1:0][31:0] c, output logic [N-1:0][31:0] y);
  for (genvar i = 0; i < N; i++) begin : ln lane_t u (.clk, .sa(sa[i]), .sb(sb[i]), .a(a[i]), .b(b[i]), .c(c[i]), .y(y[i])); end
endmodule
