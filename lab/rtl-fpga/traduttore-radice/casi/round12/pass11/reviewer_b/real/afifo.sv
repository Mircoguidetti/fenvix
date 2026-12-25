// top=top clocks=wclk=2,rclk=6
module sync2 #(parameter W=1)(input clk, rst_n, input [W-1:0] d, output logic [W-1:0] q);
 (* async_reg *) logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if(!rst_n) {q,m}<='0; else {q,m}<={m,d};
endmodule
module afifo #(parameter DW=8, AW=3)(input wclk, wrst_n, rclk, rrst_n, input wen, ren, input [DW-1:0] wd, output logic [DW-1:0] rd, output logic full, empty, output logic [AW:0] wlevel);
 logic [DW-1:0] mem[2**AW]; logic [AW:0] wb, rb, wg, rg, wg_r, rg_w; 
 function automatic [AW:0] b2g(input [AW:0] b); return b ^ (b>>1); endfunction
 function automatic [AW:0] g2b(input [AW:0] g); for (int i=0;i<=AW;i++) g2b[i] = ^(g>>i); endfunction
 wire [AW:0] wbn = wb + (AW+1)'(wen & ~full), rbn = rb + (AW+1)'(ren & ~empty);
 always_ff @(posedge wclk or negedge wrst_n) if(!wrst_n) begin wb<=0; wg<=0; full<=0; end else begin wb<=wbn; wg<=b2g(wbn); full <= b2g(wbn)=={~rg_w[AW:AW-1], rg_w[AW-2:0]}; end
 always_ff @(posedge rclk or negedge rrst_n) if(!rrst_n) begin rb<=0; rg<=0; empty<=1; end else begin rb<=rbn; rg<=b2g(rbn); empty <= b2g(rbn)==wg_r; end
 always_ff @(posedge wclk) if (wen & ~full) mem[wb[AW-1:0]]<=wd;
 always_ff @(posedge rclk) if (ren & ~empty) rd<=mem[rb[AW-1:0]];
 sync2 #(AW+1) a(.clk(wclk),.rst_n(wrst_n),.d(rg),.q(rg_w)); sync2 #(AW+1) b(.clk(rclk),.rst_n(rrst_n),.d(wg),.q(wg_r));
 assign wlevel = wb - g2b(rg_w);
endmodule
module top(input wclk, rclk, arst_n, wen, ren, input [7:0] wd, output [7:0] rd, output full, empty, output [3:0] lvl);
 logic wr, rr; logic [1:0] ws, rs;
 always_ff @(posedge wclk or negedge arst_n) if (!arst_n) ws<=0; else ws<={ws[0],1'b1};
 always_ff @(posedge rclk or negedge arst_n) if (!arst_n) rs<=0; else rs<={rs[0],1'b1};
 assign wr=ws[1], rr=rs[1];
 afifo u(.wclk,.wrst_n(wr),.rclk,.rrst_n(rr),.wen,.ren,.wd,.rd,.full,.empty,.wlevel(lvl));
endmodule
