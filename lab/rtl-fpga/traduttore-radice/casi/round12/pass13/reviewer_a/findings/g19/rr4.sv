module rr4(input clk, input [7:0] a, output logic [7:0] y, n); logic en; initial begin en = 1; en <= 0; end always @(en or a) begin n = n + 1; end always_ff @(posedge clk) y <= n; endmodule
