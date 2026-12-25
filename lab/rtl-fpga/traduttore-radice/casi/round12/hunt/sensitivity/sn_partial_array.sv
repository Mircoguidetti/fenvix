module sn_partial_array(input clk, input [7:0] a, b, output logic [7:0] y, z);
  logic [7:0] x [0:1]; always @* begin x[0] = a; y = x[0] + x[1]; end always @* x[1] = b + 1; assign z = x[1];
endmodule
