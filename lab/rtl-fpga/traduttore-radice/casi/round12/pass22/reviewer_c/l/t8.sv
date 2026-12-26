module t8(input clk, input [7:0] a, output logic [7:0] y); integer i; always @(posedge clk) begin for (i=0;i<8;i=i+1) if (a[i]) y<=i; end endmodule
