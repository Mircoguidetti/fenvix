interface axi_lite_if #(parameter int AW=8, DW=32); logic [AW-1:0] awaddr, araddr; logic awvalid, awready, wvalid, wready, bvalid, bready, arvalid, arready, rvalid, rready; logic [DW-1:0] wdata, rdata; logic [DW/8-1:0] wstrb; logic [1:0] bresp, rresp;
 modport m(output awaddr, araddr, awvalid, wvalid, wdata, wstrb, bready, arvalid, rready, input awready, wready, bvalid, bresp, arready, rvalid, rdata, rresp); modport s(input awaddr, araddr, awvalid, wvalid, wdata, wstrb, bready, arvalid, rready, output awready, wready, bvalid, bresp, arready, rvalid, rdata, rresp); endinterface
module csr #(parameter int N=8) (input logic clk, rst_n, axi_lite_if.s b, output logic [N-1:0][31:0] r, input logic [31:0] hw, input logic hwv);
  logic aw_q, w_q; logic [7:0] aa; logic [31:0] wd; logic [3:0] ws; wire go = aw_q & w_q & (~b.bvalid | b.bready);
  assign b.awready = ~aw_q | go; assign b.wready = ~w_q | go; assign b.arready = ~b.rvalid | b.rready;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin aw_q<=0; w_q<=0; b.bvalid<=0; b.rvalid<=0; b.bresp<=0; b.rresp<=0; b.rdata<=0; r <= '{0: 32'hcafe_0001, default: '0}; aa<=0; wd<=0; ws<=0; end else begin
    if (b.awready) begin aw_q <= b.awvalid; aa <= b.awaddr; end if (b.wready) begin w_q <= b.wvalid; wd <= b.wdata; ws <= b.wstrb; end
    if (go) begin b.bvalid <= 1; b.bresp <= aa[7:2] >= N ? 2'b10 : 2'b00; if (aa[7:2] < N && aa[7:2] != 0) foreach (ws[i]) if (ws[i]) r[aa[2+:$clog2(N)]][i*8+:8] <= wd[i*8+:8]; end else if (b.bready) b.bvalid <= 0;
    if (hwv) r[N-1] <= r[N-1] | hw;
    if (b.arvalid & b.arready) begin b.rvalid<=1; unique case (1'b1) b.araddr[7:2] < N: begin b.rdata <= r[b.araddr[2+:$clog2(N)]]; b.rresp<=0; end default: begin b.rdata <= 32'hdead_beef; b.rresp<=2'b10; end endcase end else if (b.rready) b.rvalid<=0; end
endmodule
module axi_top(input logic clk, rst_n, input logic [7:0] awaddr, araddr, input logic awvalid, wvalid, bready, arvalid, rready, input logic [31:0] wdata, input logic [3:0] wstrb, output logic [4:0] rdy, output logic [31:0] rdata, output logic [3:0] resp, output logic [7:0][31:0] r, input logic [31:0] hw, input logic hwv);
 axi_lite_if b(); csr u(.clk, .rst_n, .b(b), .r, .hw, .hwv); assign b.awaddr=awaddr; assign b.araddr=araddr; assign {b.awvalid,b.wvalid,b.bready,b.arvalid,b.rready}={awvalid,wvalid,bready,arvalid,rready}; assign b.wdata=wdata; assign b.wstrb=wstrb; assign rdy={b.awready,b.wready,b.bvalid,b.arready,b.rvalid}; assign rdata=b.rdata; assign resp={b.bresp,b.rresp};
endmodule
