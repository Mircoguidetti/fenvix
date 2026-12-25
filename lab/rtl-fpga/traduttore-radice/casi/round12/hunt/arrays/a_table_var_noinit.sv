module a_table_var_noinit(input clk, input [2:0] i, output [7:0] a);
  logic [7:0] T [0:7]; initial for (int k = 0; k < 8; k++) T[k] = 8'(k) ^ 8'h5a; assign a = T[i];
endmodule
