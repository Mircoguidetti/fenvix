module oo9(input clk, input [7:0] a, output logic [7:0] y); wire v = 0; wire k = ~v; logic r; initial r <= k; always @(posedge clk) begin r <= a[0]; y <= {y, r}; end endmodule
