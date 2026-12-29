module t #(parameter N = 12)(input clk, rst, input [N-1:0] src, input [N-1:0][2:0] pri, input [N-1:0] en, input [2:0] th, input claim, comp, input [3:0] cid, output logic [3:0] id, output logic irq, output logic [N-1:0] pend, act);
  logic [2:0] best; logic [N-1:0] sq;
  always_comb begin best = th; id = 0; for (int i = 0; i < N; i++) if (pend[i] && en[i] && pri[i] > best) begin best = pri[i]; id = 4'(i + 1); end irq = id != 0; end
  always_ff @(posedge clk) begin sq <= src; if (rst) begin pend <= 0; act <= 0; end else begin
    for (int i = 0; i < N; i++) begin if (src[i] & ~sq[i] & ~act[i]) pend[i] <= 1; if (claim && id == i + 1) begin pend[i] <= 0; act[i] <= 1; end if (comp && cid == i + 1) act[i] <= 0; end end end
endmodule
