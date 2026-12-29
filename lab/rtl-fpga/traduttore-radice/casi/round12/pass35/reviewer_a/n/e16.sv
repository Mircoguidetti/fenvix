module t(input [0:255] sb, input [7:0] a, output [7:0] y); genvar g; generate for(g=0;g<2;g=g+1) begin:n wire [3:0] k=a[g*4+:4]; assign y[g*4+:4]=sb[{k,2'b00}+g*64+:4]; end endgenerate endmodule
