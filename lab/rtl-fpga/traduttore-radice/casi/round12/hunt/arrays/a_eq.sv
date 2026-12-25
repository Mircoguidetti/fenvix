module a_eq(input clk, input [1:0] i, input [3:0] d, output e, ne);
  logic [3:0] m [0:3], n [0:3];
  always_ff @(posedge clk) begin m[i] <= d; n[~i] <= d; end
  assign e = m == n; assign ne = m != n;
endmodule
