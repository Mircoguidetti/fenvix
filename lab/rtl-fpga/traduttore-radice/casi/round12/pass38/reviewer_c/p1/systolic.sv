package sa_pkg; parameter int DW = 8; parameter int AW = 24; typedef logic signed [DW-1:0] d_t; typedef logic signed [AW-1:0] acc_t;
 function automatic acc_t sat_add(acc_t a, acc_t b); logic signed [AW:0] t; t = a + b; if (t > $signed({2'b00,{(AW-1){1'b1}}})) return {1'b0,{(AW-1){1'b1}}}; else if (t < $signed({2'b11,{(AW-1){1'b0}}})) return {1'b1,{(AW-1){1'b0}}}; return t[AW-1:0]; endfunction
endpackage
module pe import sa_pkg::*; (input logic clk, rst_n, en, load, input d_t a_i, input acc_t p_i, input d_t w_i, output d_t a_o, output acc_t p_o, output d_t w_o);
  d_t w; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a_o <= '0; p_o <= '0; w <= '0; end
   else begin if (load) w <= w_i; if (en) begin a_o <= a_i; p_o <= sat_add(p_i, acc_t'(a_i * w)); end end
  assign w_o = w;
endmodule
module systolic import sa_pkg::*; #(parameter int R = 4, C = 4)(input logic clk, rst_n, en, load, input d_t [R-1:0] a, input d_t [C-1:0] w, output acc_t [C-1:0] p);
  d_t ah [R][C+1]; acc_t pv [R+1][C]; d_t wv [R+1][C];
  for (genvar r = 0; r < R; r++) begin : g_r
    logic signed [DW-1:0] sk [r+1];
    if (r == 0) begin assign sk[0] = a[0]; end else begin
     assign sk[0] = a[r];
     for (genvar k = 1; k <= r; k++) always_ff @(posedge clk) if (en) sk[k] <= sk[k-1]; end
    assign ah[r][0] = sk[r];
    for (genvar c = 0; c < C; c++) begin : g_c
      pe u (.clk, .rst_n, .en, .load, .a_i(ah[r][c]), .p_i(pv[r][c]), .w_i(wv[r][c]), .a_o(ah[r][c+1]), .p_o(pv[r+1][c]), .w_o(wv[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin assign pv[0][c] = '0; assign wv[0][c] = w[c]; assign p[c] = pv[R][c]; end
endmodule
