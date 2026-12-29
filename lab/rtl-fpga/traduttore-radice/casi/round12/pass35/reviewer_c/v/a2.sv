module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] y); logic [3:0] m[4]; always @(posedge clk) begin m[i] = a; m[i+1] = m[i] + 1; y <= m[i] ^ m[2]; end endmodule
