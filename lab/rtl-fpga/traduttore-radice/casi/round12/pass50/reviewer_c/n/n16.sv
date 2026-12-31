module n16 (input clk, input [15:0] d, output logic signed [15:0] q, output logic [15:0] r); 
  logic [7:0] a, b; assign a = d[7:0], b = d[15:8];
  always_ff @(posedge clk) begin q <= 16'(d[15:12]) ^ 16'(a); r <= {b, a}; end endmodule
