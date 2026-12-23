module union_packed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef union packed {logic [7:0] x; logic [1:0][3:0] y;} u_t; u_t u; assign u.x = d; always @(posedge clk) q <= u.y[1];
endmodule

