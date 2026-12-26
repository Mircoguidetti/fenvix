module t(input [3:0] a, output logic [7:0] g); logic [7:0] ROM [16]; assign g = ROM[a]; initial begin ROM[0] = 8'h4f; ROM[5] = 3; end endmodule
