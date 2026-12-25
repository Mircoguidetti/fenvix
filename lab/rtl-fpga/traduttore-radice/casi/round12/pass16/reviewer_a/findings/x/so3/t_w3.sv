module t_w3(input clk, input [7:0] a, output logic [7:0] o); struct packed {logic [3:0] x, y;} s; always_comb begin o = s.x; s.x = a[3:0]; s.y = a[7:4]; end endmodule
