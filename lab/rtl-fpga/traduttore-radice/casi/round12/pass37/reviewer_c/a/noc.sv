interface link_if #(parameter int W=16) (input logic clk); logic vld, rdy; logic [W-1:0] data; logic [1:0] dst;
  modport src(output vld, data, dst, input rdy); modport snk(input vld, data, dst, output rdy); endinterface
module rr_arb #(parameter int N=4) (input logic clk, rst_n, input logic [N-1:0] req, input logic adv, output logic [N-1:0] gnt);
  logic [N-1:0] mask, mreq, g1, g2;
  assign mreq = req & mask; assign g1 = mreq & (~mreq + 1'b1); assign g2 = req & (~req + 1'b1);
  assign gnt = |mreq ? g1 : g2;
  always_ff @(posedge clk, negedge rst_n) if (!rst_n) mask <= '1; else if (adv && |gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module buf1 #(parameter int W=16) (input logic clk, rst_n, link_if.snk i, link_if.src o);
  logic full;
  assign i.rdy = ~full | o.rdy; assign o.vld = full;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) full <= 0; else if (i.rdy) full <= i.vld;
  always_ff @(posedge clk) if (i.vld & i.rdy) begin o.data <= i.data; o.dst <= i.dst; end
endmodule
module noc (input logic clk, rst_n, input logic [3:0] iv, output logic [3:0] ir, input logic [3:0][15:0] id, input logic [3:0][1:0] idst, output logic [3:0] ov, input logic [3:0] orr, output logic [3:0][15:0] od);
  link_if #(16) a[4](clk); link_if #(16) b[4](clk);
  logic [3:0][3:0] rq, gt; logic [3:0][15:0] bd; logic [3:0] bv;
  for (genvar i=0;i<4;i++) begin : p
    assign a[i].vld = iv[i]; assign a[i].data = id[i]; assign a[i].dst = idst[i]; assign ir[i] = a[i].rdy;
    buf1 u(.clk, .rst_n, .i(a[i]), .o(b[i]));
    assign bd[i] = b[i].data; assign bv[i] = b[i].vld;
    logic [3:0] col; 
    for (genvar o=0;o<4;o++) begin assign rq[o][i] = b[i].vld && b[i].dst == o; assign col[o] = gt[o][i] & orr[o]; end
    assign b[i].rdy = |col;
    rr_arb #(4) ar(.clk, .rst_n, .req(rq[i]), .adv(orr[i]), .gnt(gt[i]));
    always_comb begin od[i] = '0; for (int k=0;k<4;k++) od[i] |= bd[k] & {16{gt[i][k]}}; end
    assign ov[i] = |gt[i];
  end
endmodule
