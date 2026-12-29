module t(input logic clk, input logic [3:0] a, output logic [7:0] q); logic [7:0] m [16]; initial $readmemh("rom.hex", m); always_ff @(posedge clk) q <= m[a]; endmodule
