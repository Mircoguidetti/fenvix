//TOP top
module top(input logic [7:0] u, output g, h);
  logic [5:-2] v; assign v = u;
  assign g = v[2'sd1];
  assign h = u[3];
endmodule
