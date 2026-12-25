module cv_shift_33bit_late(input clk, input [7:0] a, output logic [7:0] l, r, output logic signed [7:0] s); typedef struct packed {logic [39:0] k; logic [7:0] v;} t; t x, y, z;
  assign x = {40'h1_0000_0001, a}, y = {40'h1_0000_0002, a}, z = {40'h1_0000_0003, a}; assign l = x.v << x.k; assign r = y.v >> y.k; assign s = $signed(z.v) >>> z.k;
endmodule
