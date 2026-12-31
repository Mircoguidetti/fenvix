module ram #(AW=5, DW=64)(input logic clk, input logic en_a, input logic [DW/8-1:0] be_a, input logic [AW-1:0] ad_a, input logic [DW-1:0] di_a, output logic [DW-1:0] do_a, input logic en_b, input logic [AW-1:0] ad_b, output logic [DW-1:0] do_b, input logic oce);
  logic [DW-1:0] mem [0:(1<<AW)-1]; logic [DW-1:0] qb;
  always_ff @(posedge clk) if (en_a) begin for (int i = 0; i < DW/8; i++) if (be_a[i]) mem[ad_a][i*8 +: 8] <= di_a[i*8 +: 8]; if (~|be_a) do_a <= mem[ad_a]; end
  always_ff @(posedge clk) begin if (en_b) qb <= mem[ad_b]; if (oce) do_b <= qb; end
endmodule
module t(input logic clk, rst, input logic wv, wl, input logic [7:0] be, input logic [63:0] wd, input logic rr, output logic wr, rv, rl, output logic [63:0] rd, output logic [1:0] st);
  logic [1:0] full; logic wb, rb; logic [4:0] wa, ra, len [2]; logic [63:0] da [2], db [2]; logic v1, v2, l1, l2, b1, b2; logic adv;
  assign wr = ~full[wb]; assign adv = rr | ~rv; assign rv = v2; assign rl = l2; assign rd = db[b2]; assign st = full;
  for (genvar i = 0; i < 2; i++) ram u(.clk, .en_a(wv & wr & wb == i), .be_a(be), .ad_a(wa), .di_a(wd), .do_a(da[i]), .en_b(adv & rb == i), .ad_b(ra), .do_b(db[i]), .oce(adv));
  always_ff @(posedge clk) if (rst) begin full <= 0; wb <= 0; rb <= 0; wa <= 0; ra <= 0; {v1, v2, l1, l2, b1, b2} <= 0; for (int i = 0; i < 2; i++) len[i] <= 0; end else begin
    if (wv & wr) begin wa <= wa + 1; if (wl || wa == '1) begin len[wb] <= wa; full[wb] <= 1; wb <= ~wb; wa <= 0; end end
    if (adv) begin v1 <= full[rb]; l1 <= full[rb] & ra == len[rb]; b1 <= rb; v2 <= v1; l2 <= l1; b2 <= b1; if (full[rb]) begin if (ra == len[rb]) begin ra <= 0; rb <= ~rb; full[rb] <= 0; end else ra <= ra + 1; end end end
endmodule
