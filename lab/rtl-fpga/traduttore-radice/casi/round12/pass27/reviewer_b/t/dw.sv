module t(input clk, input [15:0] a, output logic [15:0] y);
always_comb begin automatic int k = 3; y = a; do begin y = y + k; k--; end while (k > 0); end
endmodule
module t2(input clk, input [15:0] a, output logic [15:0] y);
always_ff @(posedge clk) begin int k; k = 0; do begin y[k] <= a[15-k]; k++; end while (k < 16); end
endmodule
