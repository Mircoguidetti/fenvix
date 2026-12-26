module min_vec(input clk, input [15:0] base, input signed [7:0] off, output logic [31:0] v, right, output e1);
  assign v = {base + 16'(off >>> 2), base}; logic [1:0][15:0] p; assign p = '{base + 16'(off >>> 2), base}; assign right = p; assign e1 = v != right;
endmodule
