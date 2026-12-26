// r5 ROM read by initial
module t(input clk, input [3:0] a, output logic [7:0] g); logic [7:0] ROM [16], R2 [16]; initial begin for (int i = 0; i < 16; i++) ROM[i] = i * 7; for (int i = 0; i < 16; i++) R2[i] = ROM[15 - i] ^ ROM[ROM[i][3:0]]; end always_ff @(posedge clk) g <= R2[a]; endmodule
