module rom1(input clk, input [3:0] a, output logic [7:0] q); logic [7:0] m [0:15]; initial begin for (int i = 0; i < 16; i++) m[i] = 8'(i * i + 3); end always_ff @(posedge clk) q <= m[a]; endmodule
