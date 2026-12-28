module afifo #(parameter DW=8, AW=3)(input wclk, wrst_n, winc, input [DW-1:0] wdata, output reg wfull, input rclk, rrst_n, rinc, output [DW-1:0] rdata, output reg rempty);
  reg [DW-1:0] mem[0:(1<<AW)-1]; reg [AW:0] wbin,wptr,rbin,rptr; reg [AW:0] wq1,wq2,rq1,rq2; wire [AW:0] wbn=wbin+(winc&~wfull), wgn=(wbn>>1)^wbn, rbn=rbin+(rinc&~rempty), rgn=(rbn>>1)^rbn;
  always @(posedge wclk) if(winc&!wfull) mem[wbin[AW-1:0]]<=wdata; assign rdata=mem[rbin[AW-1:0]];
  always @(posedge wclk or negedge wrst_n) if(!wrst_n) {wbin,wptr,wq2,wq1}<=0; else {wbin,wptr,wq2,wq1}<={wbn,wgn,wq1,rptr};
  always @(posedge rclk or negedge rrst_n) if(!rrst_n) {rbin,rptr,rq2,rq1}<=0; else {rbin,rptr,rq2,rq1}<={rbn,rgn,rq1,wptr};
  always @(posedge wclk or negedge wrst_n) if(!wrst_n) wfull<=0; else wfull<= wgn=={~wq2[AW:AW-1],wq2[AW-2:0]};
  always @(posedge rclk or negedge rrst_n) if(!rrst_n) rempty<=1; else rempty<= rgn==rq2;
endmodule
