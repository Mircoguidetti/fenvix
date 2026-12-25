module t(input clk, input rst_n, input [1:0] av, input [1:0][15:0] ad, input [3:0] cv, input [3:0][5:0] ci, input fl, input [5:0] fi, output logic [1:0] rv, output logic [1:0][15:0] rd, output logic [6:0] cnt);
  logic [63:0] vld, dn; logic [15:0] m[64]; logic [5:0] h, tl;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin vld <= 0; dn <= 0; h <= 0; tl <= 0; end else begin
    for (int i = 0; i < 2; i++) if (av[i] && !vld[tl + 6'(i)]) begin m[tl + 6'(i)] <= ad[i]; vld[tl + 6'(i)] <= 1; dn[tl + 6'(i)] <= 0; end tl <= tl + 6'(av[0]) + 6'(av[1]);
    for (int i = 0; i < 4; i++) if (cv[i]) dn[ci[i]] <= 1; for (int i = 0; i < 2; i++) if (rv[i]) vld[h + 6'(i)] <= 0; h <= h + 6'(rv[0]) + 6'(rv[1]);
    if (fl) for (int i = 0; i < 64; i++) if (6'(i - fi) < 6'(tl - fi)) vld[i] <= 0; end
  always_comb begin rv[0] = vld[h] & dn[h]; rv[1] = rv[0] & vld[h + 6'd1] & dn[h + 6'd1]; rd[0] = m[h]; rd[1] = m[h + 6'd1]; cnt = 0; for (int i = 0; i < 64; i++) cnt += 7'(vld[i]); end
endmodule
