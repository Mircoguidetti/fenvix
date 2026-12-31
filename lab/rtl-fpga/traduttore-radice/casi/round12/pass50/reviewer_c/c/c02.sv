// Winograd F(2x2,3x3): transform in/out in functions on 4x4 arrays typedef, 16 channels
package wg_pkg; typedef logic signed [15:0] m4_t [4][4]; typedef logic signed [3:0][3:0][15:0] p4_t;
  function automatic p4_t tin(input p4_t d);
    logic signed [15:0] t [4][4]; p4_t r;
    for (int j = 0; j < 4; j++) begin t[0][j] = $signed(d[0][j]) - $signed(d[2][j]); t[1][j] = $signed(d[1][j]) + $signed(d[2][j]); t[2][j] = $signed(d[2][j]) - $signed(d[1][j]); t[3][j] = $signed(d[1][j]) - $signed(d[3][j]); end
    for (int i = 0; i < 4; i++) begin r[i][0] = t[i][0] - t[i][2]; r[i][1] = t[i][1] + t[i][2]; r[i][2] = t[i][2] - t[i][1]; r[i][3] = t[i][1] - t[i][3]; end
    return r;
  endfunction
  typedef logic signed [1:0][1:0][19:0] o2_t; typedef logic signed [3:0][3:0][31:0] w4_t;
  function automatic o2_t tout(input w4_t m);
    logic signed [35:0] t [2][4]; o2_t r;
    for (int j = 0; j < 4; j++) begin t[0][j] = 36'($signed(m[0][j])) + 36'($signed(m[1][j])) + 36'($signed(m[2][j])); t[1][j] = 36'($signed(m[1][j])) - 36'($signed(m[2][j])) - 36'($signed(m[3][j])); end
    for (int i = 0; i < 2; i++) begin r[i][0] = 20'((t[i][0] + t[i][1] + t[i][2]) >>> 4); r[i][1] = 20'((t[i][1] - t[i][2] - t[i][3]) >>> 4); end
    return r;
  endfunction
endpackage
module c02 import wg_pkg::*; #(parameter int C = `ifdef SZ `SZ `else 2 `endif) (input logic clk, rst_n, input logic v, input p4_t d [C], input p4_t k [C], output o2_t y, output logic ov);
  p4_t t [C], k1 [C]; w4_t pr; o2_t yy; logic v1, v2;
  always_ff @(posedge clk) if (v) begin foreach (d[c]) begin t[c] <= tin(d[c]); k1[c] <= k[c]; end end
  always_ff @(posedge clk) begin automatic w4_t s = '0; for (int c = 0; c < C; c++) for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) s[i][j] += 32'($signed(t[c][i][j])) * 32'($signed(k1[c][i][j])); if (v1) pr <= s; end
  assign yy = tout(pr);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {v1, v2, ov} <= 0; y <= '0; end else begin {ov, v2, v1} <= {v2, v1, v}; if (v2) for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) y[i][j] <= y[i][j] + yy[i][j]; end
endmodule
