module min_inside(input clk, input [15:0] base, x, input signed [7:0] off, output logic hit, right, output e1);
  logic [15:0] lo; assign lo = base + 16'(off >>> 2);
  assign hit = x inside {[base + 16'(off >>> 2) : 16'hfff0]};
  assign right = x >= lo && x <= 16'hfff0; assign e1 = hit != right;
endmodule
