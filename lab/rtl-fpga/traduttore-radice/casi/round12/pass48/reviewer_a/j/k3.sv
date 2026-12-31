module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin : o y = a; if (s == 3) begin y = b; if (s != 3) disable o; y = c; end y = y + 1; z = y; end
endmodule
