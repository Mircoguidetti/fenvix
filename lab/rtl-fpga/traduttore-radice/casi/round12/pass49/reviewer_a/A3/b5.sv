//TOP top
module top(input logic [7:0] u, output g, h);
  logic [5:-2] v; assign v = u;
  assign g = v[3'd5];
  assign h = u[7];
endmodule
