module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin y = a; for (int i = 0; i < 4; i++) begin if (s[i]) begin y = y + b; if (!s[i]) continue; y = y ^ c; end y = y + 1; end z = y; end
endmodule
