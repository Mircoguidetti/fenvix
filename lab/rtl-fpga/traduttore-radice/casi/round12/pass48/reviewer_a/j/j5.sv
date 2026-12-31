module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin y = a; if (!en) y = c; else for (int i = 0; i < 4; i++) begin if (!en) break; y = y + b; end z = y; end
endmodule
