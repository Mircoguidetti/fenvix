module ii1(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] m; wire [7:0] n = m + 1; always @(posedge clk) begin y <= n; m = a; end always @(posedge clk) z <= n; endmodule
