module t(input clk, input [1:0] a, input [1:0] d, output logic [3:0] y); logic [3:0] m; always @(posedge clk) begin m[3 +: 2] <= d; end assign y = m; endmodule
