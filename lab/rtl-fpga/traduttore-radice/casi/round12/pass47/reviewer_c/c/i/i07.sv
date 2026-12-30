module i07 (input logic clk, input logic [15:0] i, input logic signed [23:0] a, output logic signed [23:0] x1, x2, x3, x4);
  typedef struct packed {logic [1:0] m; logic signed [9:0] v; logic [3:0] s;} t_t; t_t t; assign t = i; wire signed [9:0] v = i[13:4];
  assign x1 = a + t.v; assign x2 = $signed(t.v); assign x3 = a + v; assign x4 = a + $signed(t.v);
endmodule
