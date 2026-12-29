module tb; reg clk=0; reg [3:0] a=5, r=5; reg [7:0] d=0; wire [7:0] q; wire en; t u(clk,a,r,d,q,en); integer i;
initial begin u.en=0; for (i=0;i<64;i=i+1) u.m[i]=0; for (i=1;i<7;i=i+1) begin #5 d=i*17; #5 clk=1; #1 $display("edge %0d d=%h en=%b q=%h", i, d, en, q); #4 clk=0; end end endmodule
