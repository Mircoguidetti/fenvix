module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin y = a; if (en) begin for (int i = 0; i < 4; i++) begin y = y + b; if (!en) break; y = y ^ c; end end y = y + 1; z = y; end
endmodule
