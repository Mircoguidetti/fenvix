// 32x32 cells of struct, one always_ff, modes, unpacked 2D array of structs
package ce; typedef enum logic [1:0] {IDLE, LOAD, MAC, SHIFT} m_e; typedef struct packed {logic signed [7:0] w, a; logic signed [23:0] s; logic v;} c_t; endpackage
module h03 import ce::*; #(parameter int N = 32) (input logic clk, rst_n, input m_e m, input logic signed [N-1:0][7:0] a, input logic signed [N-1:0][7:0] w, input logic [N-1:0] v, output logic signed [N-1:0][23:0] o, output logic [N-1:0] ov);
  c_t c [N][N];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) c[i][j] <= '0;
    else for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin automatic c_t l = j == 0 ? '{w: '0, a: a[i], s: '0, v: v[i]} : c[i][j-1]; automatic c_t u = i == 0 ? '{w: w[j], a: '0, s: '0, v: 1'b0} : c[i-1][j];
      unique case (m) LOAD: c[i][j].w <= u.w; MAC: begin c[i][j].a <= l.a; c[i][j].v <= l.v; if (l.v) c[i][j].s <= u.s + l.a * c[i][j].w; else c[i][j].s <= u.s; end SHIFT: c[i][j].s <= u.s; IDLE: ; endcase end
  always_comb for (int j = 0; j < N; j++) begin o[j] = c[N-1][j].s; ov[j] = c[N-1][j].v; end
endmodule
