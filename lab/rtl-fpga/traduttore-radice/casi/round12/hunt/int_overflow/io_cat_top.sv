module io_cat_top(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output y, z);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = {m[0], m[1]}, r = {m[1], m[0]}; assign q = p >> 5; assign z = p < r; assign y = {m[0], m[1]} > {m[1], m[0]};
endmodule
