module q(input clk, input rst, input [3:0] d, output [3:0] o, output ovf, output ovf2, output z);
  reg [3:0] a = 0; reg overflow_reg = 1'b0; reg ov2 = 1'b0; reg never = 1'b0;
  always @(posedge clk) begin overflow_reg <= 1'b0; a <= d; if (rst) begin a <= 0; ov2 <= 1'b0; end end
  assign o = a; assign ovf = overflow_reg; assign ovf2 = ov2; assign z = never;
endmodule
