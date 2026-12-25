module to_table_comb(input clk, input [2:0] a, b, output logic [3:0] y, output logic [6:0] z);
  always_comb begin y = 0; z = 7'h11; if (a == b) y = 4'd7; else if (a > b) begin y = a - b; if (b[0]) z = {a, b, 1'b1}; else z[3:0] = a ^ b; end else y = {1'b1, b - a}; if (a[2] & b[1]) z[6] = ~z[6]; y = y + (a[1] ? 4'd3 : 4'd1); end
endmodule
