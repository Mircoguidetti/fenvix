module k2(input clk, input [3:0] a, output logic [7:0] q); logic [7:0] rom [16]; initial $readmemh("w.hex",rom); always_ff @(posedge clk) q<=rom[a]; endmodule
