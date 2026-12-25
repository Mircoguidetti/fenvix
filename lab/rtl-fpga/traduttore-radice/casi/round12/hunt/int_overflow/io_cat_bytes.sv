module io_cat_bytes(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q, output z);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = {m[0], m[1], m[2], m[3]}; assign q = p >> 5; assign z = p < {m[3], m[2], m[1], m[0]};
endmodule
