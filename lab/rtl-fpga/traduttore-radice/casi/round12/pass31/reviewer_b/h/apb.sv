package p; typedef struct packed { logic [15:0] period; logic [7:0] pre; logic en; logic one; logic [5:0] pad; } ctl_t; localparam logic [11:0] BASE=12'h400; typedef enum logic [11:0] {CTL=BASE, CMP=BASE+4, CNT=BASE+8, ST=BASE+12} reg_e; endpackage
interface apb_if(input logic clk); logic psel, pen, pwr; logic [11:0] pa; logic [31:0] pwd, prd; logic prdy; modport s(input psel,pen,pwr,pa,pwd,clk, output prd,prdy); modport m(output psel,pen,pwr,pa,pwd, input prd,prdy); endinterface
module tim import p::*; (apb_if.s b, input rst_n, output logic irq, output logic pwm);
 ctl_t c; logic [15:0] cmp, cnt; logic [7:0] ps; logic ov; wire wr = b.psel & b.pen & b.pwr; wire tick = c.en && ps==c.pre;
 always_ff @(posedge b.clk or negedge rst_n) if(!rst_n) begin c<='0; cmp<='0; cnt<='0; ps<='0; ov<=0; end else begin
  if(c.en) ps <= tick ? 8'd0 : ps+8'd1;
  if(tick) begin if(cnt>=c.period) begin cnt<=0; ov<=1; if(c.one) c.en<=0; end else cnt<=cnt+16'd1; end
  if(wr) unique case(b.pa) CTL: c<=b.pwd; CMP: cmp<=b.pwd[15:0]; CNT: cnt<=b.pwd[15:0]; ST: if(b.pwd[0]) ov<=0; default:; endcase end
 always_comb begin b.prd='0; case(reg_e'(b.pa)) CTL: b.prd=c; CMP: b.prd={16'b0,cmp}; CNT: b.prd=32'(cnt); ST: b.prd={31'b0,ov}; default: b.prd='1; endcase end
 assign b.prdy=1; assign irq=ov; assign pwm = cnt<cmp;
endmodule
module apbtop(input clk, input rst_n, input psel,pen,pwr, input [11:0] pa, input [31:0] pwd, output [31:0] prd, output prdy, irq, pwm);
 apb_if i(clk); assign i.psel=psel; assign i.pen=pen; assign i.pwr=pwr; assign i.pa=pa; assign i.pwd=pwd; assign prd=i.prd; assign prdy=i.prdy; tim t(.b(i), .*);
endmodule
