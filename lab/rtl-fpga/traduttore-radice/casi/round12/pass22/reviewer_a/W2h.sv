module t(input [3:0] a, output logic [7:0] g); logic [7:0] ROM [16]; assign g = ROM[a]; initial begin for (int i = 0; i < 16; i++) ROM[i] = 8'h4f; end endmodule
