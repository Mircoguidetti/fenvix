module struct_compare(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  typedef struct packed {logic signed [3:0] x; logic [3:0] y;} s_t; s_t s, r; assign s = d; assign r = e; always @(posedge clk) q <= {s == r, s < r, s.x < r.x};
endmodule

