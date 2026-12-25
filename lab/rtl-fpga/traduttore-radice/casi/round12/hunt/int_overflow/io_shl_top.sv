module io_shl_top(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output z);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = 32'(m[0]) << 16; assign q = p >> 20; assign z = p > (32'(m[1]) << 16);
endmodule
