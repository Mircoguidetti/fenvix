module pad(inout p, input o, oe, output i); assign p=oe?o:1'bz; assign i=p; endmodule
module t(input clk, input a,b,oa,ob, output y,y1); wire w; pad p0(w,a,oa,y); pad p1(w,b,ob&~oa,y1); endmodule
