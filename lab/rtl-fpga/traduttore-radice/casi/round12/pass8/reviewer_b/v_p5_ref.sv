module t(input clk, input [5:0] n, output [63:0] y); genvar i; for (i=0;i<64;i=i+1) begin assign y[i] = i==1 ? n==6'd1 : i==0 ? n==6'd0 : n==i; end endmodule
