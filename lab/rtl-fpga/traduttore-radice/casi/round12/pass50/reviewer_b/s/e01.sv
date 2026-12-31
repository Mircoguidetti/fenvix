// systolic array: weights through a chain, valid diagonals, scan chain, clock gated by row with a latch
module icg(input logic c, e, te, output logic g); logic l; always_latch if (!c) l = e | te; assign g = c & l; endmodule
module pe #(parameter AW=8, BW=8, SW=24)(input logic ck, gk, rn, se, si, input logic ld, input logic signed [AW-1:0] a, input logic signed [SW-1:0] s, input logic signed [BW-1:0] w, output logic signed [AW-1:0] ao, output logic signed [SW-1:0] so, output logic signed [BW-1:0] wo, output logic sco);
  logic signed [BW-1:0] wq; assign wo = wq, sco = wq[BW-1];
  always_ff @(posedge ck or negedge rn) if (!rn) wq <= '0; else if (se) wq <= {wq[BW-2:0], si}; else if (ld) wq <= w;
  always_ff @(posedge gk or negedge rn) if (!rn) begin ao <= '0; so <= '0; end else begin ao <= a; so <= s + a * wq; end
endmodule
module e01 #(parameter R=SIZE, C=SIZE)(input logic clk, rst_n, te, se, si, ld, input logic [R-1:0] en, input logic signed [R-1:0][7:0] a, input logic signed [C-1:0][7:0] w, output logic signed [C-1:0][23:0] o, output logic sco);
  logic signed [7:0] h [R][C+1]; logic signed [23:0] v [R+1][C]; logic signed [7:0] wv [R+1][C]; logic [R*C:0] sc; logic [R-1:0] gk; assign sc[0] = si, sco = sc[R*C];
  for (genvar r = 0; r < R; r++) begin : gr icg u_g(.c(clk), .e(en[r]), .te, .g(gk[r])); assign h[r][0] = $signed(a[r]);
    for (genvar c = 0; c < C; c++) begin : gc if (r == 0) begin assign v[0][c] = '0; assign wv[0][c] = $signed(w[c]); assign o[c] = v[R][c]; end
      pe u(.ck(clk), .gk(gk[r]), .rn(rst_n), .se, .si(sc[r*C+c]), .ld, .a(h[r][c]), .s(v[r][c]), .w(wv[r][c]), .ao(h[r][c+1]), .so(v[r+1][c]), .wo(wv[r+1][c]), .sco(sc[r*C+c+1])); end end
endmodule
