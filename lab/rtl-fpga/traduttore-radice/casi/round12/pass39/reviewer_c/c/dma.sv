// 2-D strided DMA descriptor engine with credits
package dp; typedef struct packed {logic [31:0] src; logic [31:0] dst; logic [15:0] len; logic [15:0] rows; logic signed [15:0] ss; logic signed [15:0] ds; logic irq;} desc_t;
 typedef enum logic [2:0] {I,F,R,W,N,D} st_t; function automatic logic [31:0] al(logic [31:0] a, int unsigned b); return a & ~32'(b-1); endfunction endpackage
module dma import dp::*;(input clk, input rst_n, input desc_t d, input dv, output logic dr, output logic arv, input arr, output logic [31:0] ara, output logic [7:0] arl, input rv, input [63:0] rd, output logic wv, input wr, output logic [63:0] wdt, output logic [31:0] wa, output logic irq, output logic [2:0] so);
 st_t s; desc_t q; logic [15:0] rem, row; logic [4:0] cr; logic [63:0] ff [16]; logic [4:0] wp,rp; wire em = wp==rp, fu=(wp[3:0]==rp[3:0])&(wp[4]!=rp[4]);
 wire [15:0] mx = 16'((13'h1000 - {1'b0,q.src[11:0]})>>3); wire [7:0] bl = rem>16 ? (mx>16?8'd16:mx[7:0]) : (rem>mx?mx[7:0]:rem[7:0]);
 assign so=s; assign dr = s==I; assign arv = s==R && cr>=bl; assign ara=al(q.src,8); assign arl=bl-1; assign wv=~em; assign wdt=ff[rp[3:0]];
 always_ff @(posedge clk) if (rv & ~fu) ff[wp[3:0]]<=rd;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=I; q<='0; rem<=0; row<=0; cr<=16; wp<=0; rp<=0; irq<=0; wa<=0; end else begin
  irq<=0; if (rv&~fu) wp<=wp+1; if (wv&wr) begin rp<=rp+1; wa<=wa+8; end
  unique case (s) I: if (dv) begin q<=d; s<=F; end F: begin rem<=q.len; row<=q.rows; wa<=q.dst; s<= q.len==0||q.rows==0 ? D:R; end
   R: if (arv&arr) begin rem<=rem-bl; q.src<=q.src+{bl,3'b0}; if (rem==bl) s<=N; end
   N: begin row<=row-1; q.src<=q.src+32'(q.ss); rem<=q.len; s<= row==1?W:R; end W: if (em) s<=D; D: begin irq<=q.irq; s<=I; end default: s<=I; endcase
  cr <= cr - ((arv&arr)?bl[4:0]:5'd0) + 5'(wv&wr); end
endmodule
