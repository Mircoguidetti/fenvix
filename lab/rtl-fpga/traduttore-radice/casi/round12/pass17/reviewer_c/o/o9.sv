module t(input clk, input [99:0] a, output logic [15:0] y, z); logic [6:0] n = 90; always_comb y = a[n +: 16]; always_ff @(posedge clk) z <= a[n -: 16] ^ y; endmodule
