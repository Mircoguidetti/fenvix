module sync2 #(parameter W=4) (input wire c, input wire rn, input wire [W-1:0] d, output reg [W-1:0] q);
  reg [W-1:0] m; always @(posedge c or negedge rn) if (!rn) {q,m} <= 0; else {q,m} <= {m,d};
endmodule
module afifo #(parameter DW=16, AW=3) (input wclk, input rclk, input rst_n, input push, input [DW-1:0] din, output full, output almost_full, input pop, output [DW-1:0] dout, output empty, output logic [AW:0] rcount);
  reg [DW-1:0] ram [0:(1<<AW)-1]; reg [AW:0] wb, wg, rb, rg; wire [AW:0] wg_r, rg_w;
  logic [1:0] wr, rr;
  always_ff @(posedge wclk or negedge rst_n) if (!rst_n) wr <= '0; else wr <= {wr[0],1'b1};
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) rr <= '0; else rr <= {rr[0],1'b1};
  function automatic [AW:0] g2b(input [AW:0] g); for (int i=0;i<=AW;i++) g2b[i] = ^(g >> i); endfunction
  function automatic [AW:0] b2g(input [AW:0] b); b2g = b ^ (b >> 1); endfunction
  wire [AW:0] wn = wb + (push & ~full), rn = rb + {{AW{1'b0}}, pop & ~empty};
  always @(posedge wclk or negedge wr[1]) if (!wr[1]) begin wb <= 0; wg <= 0; end else begin wb <= wn; wg <= b2g(wn); end
  always @(posedge rclk or negedge rr[1]) if (!rr[1]) begin rb <= 0; rg <= 0; end else begin rb <= rn; rg <= b2g(rn); end
  always @(posedge wclk) if (push && !full) ram[wb[AW-1:0]] <= din;
  sync2 #(AW+1) s0(.c(rclk), .rn(rr[1]), .d(wg), .q(wg_r)); sync2 #(.W(AW+1)) s1(wclk, wr[1], rg, rg_w);
  assign full = wg == {~rg_w[AW:AW-1], rg_w[AW-2:0]}; assign empty = rg == wg_r; assign dout = ram[rb[AW-1:0]];
  assign almost_full = (wb - g2b(rg_w)) >= (1<<AW)-2;
  always_ff @(posedge rclk) rcount <= g2b(wg_r) - rb;
endmodule
