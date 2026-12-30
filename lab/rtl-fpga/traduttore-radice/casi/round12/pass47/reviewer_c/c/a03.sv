// systolic weight-stationary, 16x16 with skew registers and interfaces
interface pe_if #(parameter int AW = 8, PW = 24) (input logic clk); logic signed [AW-1:0] a; logic signed [PW-1:0] p; logic v; modport src (output a, p, v); modport dst (input a, p, v); endinterface
module pe #(parameter int AW = 8, PW = 24) (input logic clk, rst_n, load, input logic signed [AW-1:0] a_i, output logic signed [AW-1:0] a_o, input logic signed [PW-1:0] p_i, output logic signed [PW-1:0] p_o, input logic v_i, output logic v_o);
  logic signed [AW-1:0] w [2]; logic sel;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin a_o <= '0; p_o <= '0; v_o <= 0; sel <= 0; w <= '{default: '0}; end
    else begin
      v_o <= v_i; a_o <= a_i;
      if (load) begin w[!sel] <= p_i[AW-1:0]; p_o <= PW'(w[!sel]); end
      else if (v_i) p_o <= p_i + a_i * w[sel]; else p_o <= p_i;
      if (load && v_i) sel <= !sel;
    end
endmodule
module a03 #(parameter int R = 16, C = 16) (input logic clk, rst_n, load, input logic [R-1:0][7:0] a, input logic [R-1:0] v, input logic [C-1:0][23:0] pt, output logic [C-1:0][23:0] pb, output logic [R-1:0] vo);
  logic signed [7:0] h [R][C+1]; logic signed [23:0] d [R+1][C]; logic hv [R][C+1];
  for (genvar r = 0; r < R; r++) begin : g_r
    logic [r:0][8:0] sk;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) sk <= '0; else for (int k = 0; k <= r; k++) sk[k] <= k == 0 ? {v[r], a[r]} : sk[k-1];
    assign h[r][0] = $signed(sk[r][7:0]); assign hv[r][0] = sk[r][8]; assign vo[r] = hv[r][C];
    for (genvar c = 0; c < C; c++) begin : g_c
      pe u (.clk, .rst_n, .load, .a_i(h[r][c]), .a_o(h[r][c+1]), .p_i(d[r][c]), .p_o(d[r+1][c]), .v_i(hv[r][c]), .v_o(hv[r][c+1]));
    end
  end
  for (genvar c = 0; c < C; c++) begin assign d[0][c] = pt[c]; assign pb[c] = d[R][c]; end
endmodule
