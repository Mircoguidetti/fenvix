package p; typedef struct packed {logic [3:0] id; logic last; logic [7:0] d;} t; typedef enum logic[1:0] {I,R,D} s; function automatic logic [7:0] inc(t x); return x.d+8'(x.id); endfunction endpackage
interface vr #(type T=logic); logic v, r; T d; modport s(output v,d,input r); modport k(input v,d,output r); endinterface
module ff import p::*; #(parameter N=5)(input clk,rst, vr.k i, vr.s o, output logic [$clog2(N+1)-1:0] cnt);
  t m[N]; logic [$clog2(N)-1:0] w,r;
  assign i.r = cnt!=N; assign o.v = cnt!=0; assign o.d = m[r];
  wire pu=i.v&&i.r, po=o.v&&o.r;
  always_ff @(posedge clk) if(rst) begin w<=0;r<=0;cnt<=0; end else begin
    if(pu) begin m[w]<=i.d; w <= w==N-1?'0:w+1'b1; end if(po) r<= r==N-1?'0:r+1'b1;
    cnt <= cnt+pu-po; end
endmodule
module fifo import p::*;(input clk,rst,iv,input t id,output ir,output ov,output t od,input or_,output [7:0] k, output [2:0] c1,c2);
  vr #(t) a(), b(), c(); assign a.v=iv; assign a.d=id; assign ir=a.r; assign ov=c.v; assign od=c.d; assign c.r=or_;
  ff f1(clk,rst,a,b,c1); ff #(3) f2(clk,rst,b,c,c2[1:0]); assign c2[2]=0; assign k=inc(c.d);
endmodule
