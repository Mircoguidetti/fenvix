module arb #(N=8, W=$clog2(N)) (input logic clk, rst, input logic [N-1:0] req, input logic [N-1:0][2:0] prio, input logic adv, output logic [N-1:0] gnt, output logic [W-1:0] idx, output logic any, output logic [2:0] best);
  logic [N-1:0] mask, cand, m;
  always_comb begin
    best = '0; foreach (req[i]) if (req[i] && prio[i] > best) best = prio[i];
    foreach (cand[i]) cand[i] = req[i] & (prio[i] == best);
    m = |(cand & mask) ? cand & mask : cand;
    gnt = m & (~m + 1'b1); any = |m; idx = 'x;
    unique0 case (1'b1) gnt[0]: idx = 0; gnt[1]: idx = 1; gnt[2]: idx = 2; gnt[3]: idx = 3; gnt[4]: idx = 4; gnt[5]: idx = 5; gnt[6]: idx = 6; gnt[7]: idx = 7; default: idx = '0; endcase
  end
  always_ff @(posedge clk) if (rst) mask <= '1; else if (adv && any) mask <= ~((gnt - 1) | gnt);
endmodule
