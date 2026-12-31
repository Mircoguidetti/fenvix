module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin : o y = a; if (en) begin if (en) begin y = b; disable o; end else y = c; end y = y + 1; end assign z = y;
endmodule
