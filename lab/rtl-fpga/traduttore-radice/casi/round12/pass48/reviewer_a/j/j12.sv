module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
always_comb begin : o y = a; if (en | e2) begin y = b; if (en) disable o; y = c; if (e2) disable o; y = 0; end y = y + 1; end assign z = y;
endmodule
