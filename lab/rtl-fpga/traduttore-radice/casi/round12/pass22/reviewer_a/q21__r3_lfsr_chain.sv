// r3 lfsr chain
module t(input clk, input [3:0] a, output logic [7:0] g); logic [7:0] ROM [16]; initial begin automatic logic [7:0] x = 1; for (int i = 0; i < 16; i++) begin ROM[i] = x; x = {x[6:0], x[7] ^ x[5] ^ x[4] ^ x[3]}; end end always_ff @(posedge clk) g <= ROM[a]; endmodule
