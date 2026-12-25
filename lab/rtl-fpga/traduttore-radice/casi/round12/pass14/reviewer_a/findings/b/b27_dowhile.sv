module t(input clk, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) begin int i=0; do begin q[i] <= a[7-i]; i++; end while (i<8); end endmodule
