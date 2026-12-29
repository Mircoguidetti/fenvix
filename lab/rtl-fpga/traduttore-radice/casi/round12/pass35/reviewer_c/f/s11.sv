module t(input clk, input [3:0] a, input [1:0] i, j, output logic y); logic [3:0] r; wire g = r[0] ^ i[0]; always @(posedge clk) begin r[0] = a[0]; r[1] = g; r[2] = ~g; end assign y = ^r; endmodule
