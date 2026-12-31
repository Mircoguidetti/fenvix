module t(input clk, input [7:0] a, output logic [7:0] y);
 int n; always_ff @(posedge clk) begin for (n=0;n<8;n=n+1) y[n] <= a[7-n]; end
endmodule
