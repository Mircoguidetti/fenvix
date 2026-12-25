module t(input clk, input [3:0] a, output logic [3:0] y); logic s, p; always_ff @(posedge clk) begin s = a[0]; p = a[1]; s = 0; end wire w = s; always_ff @(posedge w) y <= y + 1; endmodule
