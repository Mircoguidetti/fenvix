module t(input clk, input [3:0] a, input [1:0] i, j, output logic [3:0] y); logic [3:0] m[4]; wire [3:0] w = m[j] + 1; always @(posedge clk) begin m[i] = a; y <= w; end endmodule
