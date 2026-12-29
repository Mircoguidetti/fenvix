module t(input clk, input [7:0] a, output logic [3:0] y); integer i; always @(posedge clk) begin for (i=0;i<8 && !a[i];i=i+1); y <= i; end endmodule
