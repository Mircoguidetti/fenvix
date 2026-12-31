// iterative radix-4 divider / sqrt style unit, plus fma with 3 operands
typedef enum logic [1:0] {I, B, N, D} s_e;
module lane_t (input logic clk, rst_n, go, input logic [31:0] a, b, output logic [31:0] q, output logic rdy, dz, input logic [31:0] x, y, z, output logic [31:0] fma);
  s_e s; logic [26:0] r; logic [25:0] qm; logic [23:0] dv; logic [3:0] cnt; logic sg; logic signed [9:0] ex; logic [27:0] d1, d2, d3, r4, n;
  assign d1 = {4'b0, dv}, d2 = d1 << 1, d3 = d1 + d2, r4 = {r[25:0], 2'b0}; logic [1:0] qd;
  always_comb if (r4 >= d3) begin qd = 3; n = r4 - d3; end else if (r4 >= d2) begin qd = 2; n = r4 - d2; end else if (r4 >= d1) begin qd = 1; n = r4 - d1; end else begin qd = 0; n = r4; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= I; q <= '0; rdy <= 0; dz <= 0; r <= '0; qm <= '0; dv <= '0; cnt <= '0; sg <= 0; ex <= '0; end else case (s)
    I: begin rdy <= 0; if (go) begin sg <= a[31] ^ b[31]; ex <= $signed({2'b0, a[30:23]}) - $signed({2'b0, b[30:23]}) + 10'sd127; dv <= {1'b1, b[22:0]}; dz <= b[30:0] == 0;
      if (a[22:0] >= b[22:0]) begin r <= 27'({1'b1, a[22:0]} - {1'b1, b[22:0]}); qm <= 26'd1; end else begin r <= {2'b0, 1'b1, a[22:0], 1'b0} - {3'b0, 1'b1, b[22:0]}; qm <= 26'd1; ex <= $signed({2'b0, a[30:23]}) - $signed({2'b0, b[30:23]}) + 10'sd126; end cnt <= 4'd12; s <= b[30:0] == 0 ? D : B; end end
    B: begin r <= n[26:0]; qm <= {qm[23:0], qd}; cnt <= cnt - 1'b1; if (cnt == 1) s <= N; end
    N: begin q <= ex <= 0 ? {sg, 31'b0} : ex >= 255 ? {sg, 8'hff, 23'b0} : {sg, ex[7:0], qm[23:1]} + 32'(qm[0] & (|r | qm[1])); s <= D; end
    default: begin rdy <= 1; s <= I; end endcase
  function automatic logic [31:0] f_fma(logic [31:0] a, b, c); logic [47:0] p; logic [75:0] pa, ca; logic [76:0] s; logic signed [10:0] e, d; logic sg, sc; int l;
    p = {1'b1, a[22:0]} * {1'b1, b[22:0]}; e = 11'(a[30:23]) + 11'(b[30:23]) - 11'sd127; sg = a[31] ^ b[31]; sc = c[31]; pa = {2'b0, p, 26'b0}; ca = {3'b0, 1'b1, c[22:0], 49'b0}; d = e - $signed({3'b0, c[30:23]});
    if (d >= 0) ca = d > 75 ? 76'd1 : (ca >> d) | 76'(|(ca & ((76'd1 << d) - 1))); else begin pa = -d > 75 ? 76'd1 : (pa >> -d) | 76'(|(pa & ((76'd1 << -d) - 1))); e = $signed({3'b0, c[30:23]}); end
    if (sg == sc) s = pa + ca; else if (pa >= ca) s = pa - ca; else begin s = ca - pa; sg = sc; end
    l = 77; for (int i = 76; i >= 0; i--) if (s[i]) begin l = 76 - i; break; end if (l == 77) return '0; s <<= l; e = e + 11'sd4 - 11'(l);
    s = s + 77'({s[53], 52'b0}); return e <= 0 ? {sg, 31'b0} : e >= 255 ? {sg, 8'hff, 23'b0} : {sg, e[7:0], s[75:53]}; endfunction
  always_ff @(posedge clk) fma <= f_fma(x, y, z);
endmodule

module t #(parameter N = 64) (input logic clk, input logic [N-1:0] rst_n, input logic [N-1:0] go, input logic [N-1:0][31:0] a, input logic [N-1:0][31:0] b, input logic [N-1:0][31:0] x, input logic [N-1:0][31:0] y, input logic [N-1:0][31:0] z, output logic [N-1:0][31:0] q, output logic [N-1:0] rdy, output logic [N-1:0] dz, output logic [N-1:0][31:0] fma);
  for (genvar i = 0; i < N; i++) begin : ln lane_t u (.clk, .rst_n(rst_n[i]), .go(go[i]), .a(a[i]), .b(b[i]), .x(x[i]), .y(y[i]), .z(z[i]), .q(q[i]), .rdy(rdy[i]), .dz(dz[i]), .fma(fma[i])); end
endmodule
