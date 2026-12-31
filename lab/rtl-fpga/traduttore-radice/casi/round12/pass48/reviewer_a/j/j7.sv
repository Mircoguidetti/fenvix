module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin : o y = a; z = 0; if (en) begin z = 1; if (en) disable o; end y = c; end
endmodule
