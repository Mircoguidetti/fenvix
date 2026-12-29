// gated clock, two clocks, gray fifo, scan
module icg(input logic clk,en,te,output logic g); logic l; always_latch if(!clk) l=en|te; assign g=clk&l; endmodule
module a5(input logic wclk,rclk,rst_n,te,si,se,input logic we,re,input logic [7:0] d,output logic [7:0] q,output logic full,empty,so);
 logic [7:0] m[8]; logic [3:0] wb,wg,rb,rg,w1,w2,r1,r2; wire [3:0] wn=wb+(we&~full); wire [3:0] rn=rb+(re&~empty); logic wg_c; icg c(.clk(wclk),.en(we&~full),.te,.g(wg_c));
 always_ff @(posedge wg_c) if (we&&!full) m[wb[2:0]]<=d;
 always_ff @(posedge wclk or negedge rst_n) if(!rst_n) begin wb<=0;wg<=0;{r2,r1}<=0; end else if(se) {wb,wg}<={wb[2:0],wg,si}; else begin wb<=wn; wg<=wn^(wn>>1); {r2,r1}<={r1,rg}; end
 always_ff @(posedge rclk or negedge rst_n) if(!rst_n) begin rb<=0;rg<=0;{w2,w1}<=0;q<=0; end else begin rb<=rn; rg<=rn^(rn>>1); {w2,w1}<={w1,wg}; if(re&&!empty) q<=m[rb[2:0]]; end
 assign full= wg=={~r2[3:2],r2[1:0]}; assign empty= rg==w2; assign so=wg[3]; endmodule
