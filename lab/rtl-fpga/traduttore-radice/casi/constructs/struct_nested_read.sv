module struct_nested_read(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef struct packed {logic [1:0] x; struct packed {logic [2:0] y; logic z;} n;} t_t; t_t w; assign w = d[5:0]; always @(posedge clk) q <= {w.n.y, w.x, w.n.z};
endmodule

