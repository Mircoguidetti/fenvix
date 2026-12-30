module sub_pe #(parameter A=8, W=8, S=24)(input logic clk, rst_n, clr, en, load, input logic signed [A-1:0] a_i, input logic signed [W-1:0] w_i, input logic signed [S-1:0] s_i, output logic signed [A-1:0] a_o, output logic signed [W-1:0] w_o, output logic signed [S-1:0] s_o);
  logic signed [W-1:0] w_q; logic signed [A+W-1:0] p; logic zg;
  assign p = a_i * w_q; assign zg = a_i == '0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {a_o, w_q, s_o} <= '0; else if (clr) s_o <= '0; else begin if (load) w_q <= w_i; if (en) begin a_o <= a_i; s_o <= zg ? s_i : s_i + S'(p); end end
  assign w_o = w_q;
endmodule
module sa(input logic clk, rst_n, clr, en, load, input logic signed [7:0] a [3], input logic signed [2:0][7:0] w, output logic signed [23:0] y [3], output logic [2:0] sat);
  logic signed [7:0] ah [3][4]; logic signed [7:0] wv [4][3]; logic signed [23:0] ps [4][3];
  logic signed [7:0] sk [3][3];
  for (genvar r = 0; r < 3; r++) begin : row
    always_ff @(posedge clk) begin sk[r][0] <= a[r]; for (int k = 1; k < 3; k++) sk[r][k] <= sk[r][k-1]; end
    assign ah[r][0] = r == 0 ? a[0] : sk[r][r == 0 ? 0 : r-1];
    for (genvar c = 0; c < 3; c++) begin : col
      if (r == 0) begin assign wv[0][c] = w[c]; assign ps[0][c] = '0; end
      sub_pe u(.clk, .rst_n, .clr, .en, .load, .a_i(ah[r][c]), .w_i(wv[r][c]), .s_i(ps[r][c]), .a_o(ah[r][c+1]), .w_o(wv[r+1][c]), .s_o(ps[r+1][c]));
    end
  end
  always_comb for (int c = 0; c < 3; c++) begin sat[c] = ps[3][c] > 24'sd8388000 || ps[3][c] < -24'sd8388000; y[c] = ps[3][c]; end
endmodule
