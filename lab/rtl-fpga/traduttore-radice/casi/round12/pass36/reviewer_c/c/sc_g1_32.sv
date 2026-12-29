// systolic array with a clock gate cell in every PE (zero gating) and scan enable
module icg(input logic clk, en, te, output logic gclk);
  logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l;
endmodule
module gpe(input logic clk, rst_n, te, input logic v, input logic signed [7:0] a, w, input logic signed [31:0] s, output logic signed [7:0] ao, output logic vo, output logic signed [31:0] so);
  logic gc; icg u(.clk, .en(v), .te, .gclk(gc));
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vo <= 0; else vo <= v;
  always_ff @(posedge gc or negedge rst_n) if (!rst_n) begin ao <= 0; so <= 0; end else begin ao <= a; so <= s + a * w; end
endmodule
module g1 #(parameter int N = 32)(input logic clk, rst_n, te, input logic [N-1:0] v, input logic signed [N-1:0][7:0] a, w, output logic signed [N-1:0][31:0] y, output logic [N-1:0] vo);
  logic signed [7:0] h [N][N+1]; logic hv [N][N+1]; logic signed [31:0] s [N+1][N];
  for (genvar i=0;i<N;i++) begin : r assign h[i][0] = a[i]; assign hv[i][0] = v[i]; assign s[0][i] = 0; assign y[i] = s[N][i]; assign vo[i] = hv[i][N];
    for (genvar j=0;j<N;j++) begin : c gpe p(.clk, .rst_n, .te, .v(hv[i][j]), .a(h[i][j]), .w(w[j]), .s(s[i][j]), .ao(h[i][j+1]), .vo(hv[i][j+1]), .so(s[i+1][j])); end end
endmodule
