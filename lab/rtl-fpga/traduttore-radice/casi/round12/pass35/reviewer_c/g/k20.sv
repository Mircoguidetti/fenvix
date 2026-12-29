module t(input clk, input [3:0] a, output logic [3:0] y); struct {logic [3:0] a[2]; int k;} s; always_ff @(posedge clk) begin y <= a; end endmodule
