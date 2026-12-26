// t - wclk=2,rclk=6@1
module sync2 #(parameter W=4)(input clk, input rst_n, input [W-1:0] d, output reg [W-1:0] q);
 reg [W-1:0] m; always @(posedge clk or negedge rst_n) if(!rst_n) {q,m} <= 0; else {q,m} <= {m,d};
endmodule
module t #(parameter DW=8, AW=3)(input wclk, rclk, rst_n, input we, re, input [DW-1:0] wd, output [DW-1:0] rd, output reg full, output reg empty, output reg [AW:0] wcount);
 reg [DW-1:0] mem [0:(1<<AW)-1]; reg [AW:0] wb, wg, rb, rg; wire [AW:0] wgs, rgs;
 wire [AW:0] wbn = wb + (we & ~full), wgn = (wbn>>1)^wbn, rbn = rb + (re & ~empty), rgn = (rbn>>1)^rbn;
 function [AW:0] g2b(input [AW:0] g); integer i; begin g2b[AW]=g[AW]; for(i=AW-1;i>=0;i=i-1) g2b[i]=g2b[i+1]^g[i]; end endfunction
 always @(posedge wclk) if (we && !full) mem[wb[AW-1:0]] <= wd;
 assign rd = mem[rb[AW-1:0]];
 always @(posedge wclk or negedge rst_n) if(!rst_n) begin wb<=0; wg<=0; full<=0; wcount<=0; end else begin wb<=wbn; wg<=wgn; full <= wgn=={~rgs[AW:AW-1],rgs[AW-2:0]}; wcount <= wbn - g2b(rgs); end
 always @(posedge rclk or negedge rst_n) if(!rst_n) begin rb<=0; rg<=0; empty<=1; end else begin rb<=rbn; rg<=rgn; empty <= rgn==wgs; end
 sync2 #(AW+1) s1(.clk(wclk),.rst_n(rst_n),.d(rg),.q(rgs)); sync2 #(AW+1) s2(.clk(rclk),.rst_n(rst_n),.d(wg),.q(wgs));
endmodule
