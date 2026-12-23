module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [1:0] k = 2'd0; reg [1:0] l;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 2'd1; else begin l <= x[1:0]; k <= x[3:2]; end
  assign o0 = {2'd0, k}; assign o1 = 4'd0;
endmodule
