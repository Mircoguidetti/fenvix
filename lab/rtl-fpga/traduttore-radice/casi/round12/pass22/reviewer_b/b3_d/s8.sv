module t(input clk, input [7:0] a, output logic [7:0] y, output logic v); 
wire [7:0] w; bufif1 b[7:0](w,a,1'b1); assign y=w; wire n1; nand #1 g(n1,a[0],a[1],a[2]); xnor (n2,n1,a[3]); assign v=n2; 
endmodule
