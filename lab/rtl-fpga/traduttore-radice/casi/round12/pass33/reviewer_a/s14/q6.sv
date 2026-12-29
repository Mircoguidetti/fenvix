module t(input clk, input [7:0] a, output logic [3:0] y); integer i; always @(posedge clk) begin y <= 0; for (i=0;i<8;i=i+1) if (a[i]) y <= i; end endmodule
