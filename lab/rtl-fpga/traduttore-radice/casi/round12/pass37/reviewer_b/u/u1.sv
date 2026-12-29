module u1(input clk,rn,input en,input [15:0] d,a,output bad,output reg [15:0] q);
 reg l; always_latch if(!clk) l=en; wire g=clk&l;
 always_ff @(posedge g or negedge rn) if(!rn) q<=16'h1234; else q<=d;
 assign bad=!rn && q!=16'h1234 && a==16'hBEEF;
endmodule
