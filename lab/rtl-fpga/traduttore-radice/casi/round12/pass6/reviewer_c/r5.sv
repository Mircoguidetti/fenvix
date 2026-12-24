module r5(input clk, input [1:0] i, j, input a, b, output logic [1:0][3:0] r);
  always_ff @(posedge clk) begin r[0] <= '0; r[0][i] <= a; end
  always_ff @(posedge clk) begin r[1] <= '0; r[1][j] <= b; end
endmodule
