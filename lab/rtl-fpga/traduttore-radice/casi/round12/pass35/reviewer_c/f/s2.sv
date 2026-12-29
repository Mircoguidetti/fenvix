module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] y); logic [3:0] m[4]; wire [3:0] w = m[2] + 1; always @(posedge clk) begin y <= w; m[i] = a; end endmodule
