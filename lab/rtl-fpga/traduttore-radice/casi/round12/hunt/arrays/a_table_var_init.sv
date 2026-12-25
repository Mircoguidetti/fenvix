module a_table_var_init(input clk, input [2:0] i, input we, output [7:0] a);
  logic [7:0] T [0:7] = '{0: 1, 5: 9, default: 8'h40}; always_ff @(posedge clk) if (we) T[i] <= T[i] + 1; assign a = T[i];
endmodule
