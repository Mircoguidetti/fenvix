typedef struct packed {logic v; logic [6:0] d;} st;
module k2(input clk, input [7:0] a, output logic [7:0] q, output st o);
  st x; assign x.v = 1'b1; assign x.d = a[6:0]; st y; assign y.v = 0; assign y.d = 7'd3; assign o = y;
  always_ff @(posedge clk) q <= x;
endmodule
