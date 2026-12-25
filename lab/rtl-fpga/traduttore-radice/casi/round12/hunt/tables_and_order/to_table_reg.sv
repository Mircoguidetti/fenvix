module to_table_reg(input clk, input [2:0] a, b, output logic [3:0] y, output logic [6:0] z);
  always_ff @(posedge clk) begin if (a == b) y <= 4'd7; else if (a > b) begin y <= a - b; if (b[0]) z <= {a, b, 1'b1}; else z[3:0] <= a ^ b; end if (a[2] & b[1]) z[6] <= a[0]; if (a == 3 && b != 2) y <= {a[0], b}; end
endmodule
