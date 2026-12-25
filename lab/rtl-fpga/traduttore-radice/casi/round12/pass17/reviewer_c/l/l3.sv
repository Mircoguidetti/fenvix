module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_ff @(posedge clk) begin static logic [3:0] n = 3; n = n + d; y <= n; end assign z = 0; endmodule
