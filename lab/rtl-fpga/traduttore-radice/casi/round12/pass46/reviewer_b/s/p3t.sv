module tb; logic [3:0] a=5; wire [7:0] y0,y1,y2,w0,w1,w2; p3 u(.*); initial #1 $display("%h %h %h  %0d %0d %0d",y0,y1,y2,w0,w1,w2); endmodule
