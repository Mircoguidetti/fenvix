module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg r1 = 1'd0; reg [3:0] r2 = 4'd14;
  reg [1:0] l2_0 = 2'd1;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin r1 <= 1'd1; end else begin l2_0 <= x[1:0]; r1 <= r1 + 1'd1; end
  always @(posedge clk) begin r2 <= (r1 + r2); end
  assign o0 = r2; assign o1 = {3'd0, r1};
endmodule
