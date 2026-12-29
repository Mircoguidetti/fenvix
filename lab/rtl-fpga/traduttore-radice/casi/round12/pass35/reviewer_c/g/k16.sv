module t(input clk, input [3:0] a, output logic [3:0] y); supply0 g; supply1 v; tri0 z0; tri1 z1; always_ff @(posedge clk) y <= a ^ {g, v, z0, z1}; endmodule
