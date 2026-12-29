// async fifo with gray pointers, 2-ff sync, scan mux
// CLK=wclk=4,rclk=6@1 
module cfifo #(parameter A=3,W=16)(input wclk, input rclk, input rst_n, input se, input si, output so, input wi, input [W-1:0] d, output logic wf, input ri, output [W-1:0] q, output logic re);
 logic [W-1:0] m [1<<A]; logic [A:0] wb,wg,rb,rg; (* async_reg *) logic [A:0] w1,w2,r1,r2;
 wire [A:0] wbn=wb+(wi&~wf); wire [A:0] wgn=(wbn>>1)^wbn; wire [A:0] rbn=rb+(ri&~re); wire [A:0] rgn=(rbn>>1)^rbn;
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) {wb,wg,wf,r1,r2}<=0; else if (se) {wb,wg}<={wb[A-1:0],wg,si}; else begin wb<=wbn; wg<=wgn; wf<=wgn=={~r2[A:A-1],r2[A-2:0]}; {r2,r1}<={r1,rg}; end
 always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin {rb,rg,w1,w2}<=0; re<=1; end else begin rb<=rbn; rg<=rgn; re<=rgn==w2; {w2,w1}<={w1,wg}; end
 always_ff @(posedge wclk) if (wi&~wf) m[wb[A-1:0]]<=d; assign q=m[rb[A-1:0]]; assign so=wg[A];
endmodule
