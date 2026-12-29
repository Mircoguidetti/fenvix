module t(input clk, input [3:0] a, output logic [3:0] y); int i; always_ff @(posedge clk) begin i = 0; do begin i++; end while (i < 3); y <= a + i; end endmodule
