module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg k = 1'd0; reg [1:0] t;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 1'd1; else begin t = x[1:0]; k <= x[2]; end
  assign o0 = {3'd0, k}; assign o1 = 4'd0;
endmodule
