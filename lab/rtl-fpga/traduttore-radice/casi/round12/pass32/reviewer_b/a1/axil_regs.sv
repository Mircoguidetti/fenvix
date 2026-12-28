module axil_regs #(parameter AW=6, DW=32)(input clk, rstn, input awvalid, output reg awready, input [AW-1:0] awaddr, input wvalid, output reg wready, input [DW-1:0] wdata, input [DW/8-1:0] wstrb, output reg bvalid, input bready, output [1:0] bresp, input arvalid, output reg arready, input [AW-1:0] araddr, output reg rvalid, input rready, output reg [DW-1:0] rdata, output [1:0] rresp);
  reg [DW-1:0] r [0:7]; reg aw_en; reg [AW-1:0] awl, arl; integer i; assign bresp=0; assign rresp=0;
  wire we = wready && wvalid && awready && awvalid; wire re = arready & arvalid & ~rvalid;
  always @(posedge clk) if(!rstn) begin awready<=0; aw_en<=1; awl<=0; end else if(~awready && awvalid && wvalid && aw_en) begin awready<=1; aw_en<=0; awl<=awaddr; end else if (bready && bvalid) begin aw_en<=1; awready<=0; end else awready<=0;
  always @(posedge clk) if(!rstn) wready<=0; else wready <= ~wready && wvalid && awvalid && aw_en;
  always @(posedge clk) if(!rstn) for(i=0;i<8;i=i+1) r[i]<=i*32'h01010101; else if(we) for(i=0;i<DW/8;i=i+1) if(wstrb[i]) r[awl[4:2]][8*i +: 8] <= wdata[(i*8)+:8];
  always @(posedge clk) if(!rstn) bvalid<=0; else if(we && ~bvalid) bvalid<=1; else if(bready) bvalid<=0;
  always @(posedge clk) if(!rstn) begin arready<=0; arl<=0; rvalid<=0; rdata<=0; end else begin arready <= ~arready & arvalid; if(~arready&arvalid) arl<=araddr; if(re) begin rvalid<=1; rdata<=r[arl[4:2]] ^ {DW{arl[5]}}; end else if(rready) rvalid<=0; end
endmodule
