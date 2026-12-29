module sram_2p #(parameter int AW=5, NB=4) (input logic clk, input logic wen, input logic [NB-1:0] be, input logic [AW-1:0] wa, input logic [NB*8-1:0] wd, input logic ren, input logic [AW-1:0] ra, output logic [NB*8-1:0] rd);
  logic [NB*8-1:0] mem [0:(1<<AW)-1];
  always_ff @(posedge clk) begin
    if (wen) for (int b=0;b<NB;b++) if (be[b]) mem[wa][b*8 +: 8] <= wd[b*8 +: 8];
    if (ren) rd <= mem[ra];
  end
endmodule
module pingpong (input logic clk, rst_n, input logic wv, input logic [31:0] wd, input logic [3:0] be, input logic wlast, input logic rreq, input logic [4:0] ra, input logic rdone, output logic wrdy, rvld, output logic [31:0] rd);
  logic wb, rb; logic [1:0] full; logic [4:0] wa; logic [1:0][31:0] q; logic rb_q;
  assign wrdy = ~full[wb];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wb<=0; rb<=0; full<=0; wa<=0; rvld<=0; rb_q<=0; end else begin
    if (wv && wrdy) begin wa <= wlast ? '0 : wa + 1'b1; if (wlast) begin full[wb] <= 1'b1; wb <= ~wb; end end
    if (rdone && full[rb]) begin full[rb] <= 1'b0; rb <= ~rb; end
    rvld <= rreq & full[rb]; rb_q <= rb;
  end
  for (genvar i=0;i<2;i++) sram_2p u(.clk, .wen(wv & wrdy & wb==i), .be, .wa, .wd, .ren(rreq && rb==i), .ra, .rd(q[i]));
  assign rd = q[rb_q];
endmodule
