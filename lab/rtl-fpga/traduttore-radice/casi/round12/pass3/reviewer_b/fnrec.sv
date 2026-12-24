module fnrec(input clk,input [3:0] n,output reg [15:0] q);function automatic [15:0] fact(input [3:0] k); fact=(k<2)?1:k*fact(k-1); endfunction always @(posedge clk) q<=fact(n&7); endmodule
