module u3(input clk,rn,input en,input [15:0] d,a,output bad,output reg [15:0] q);

 always_ff @(posedge clk or negedge rn) if(!rn) q<=16'h1234; else q<=d;
 assign bad=!rn && q!=16'h1234 && a==16'hBEEF;
endmodule
