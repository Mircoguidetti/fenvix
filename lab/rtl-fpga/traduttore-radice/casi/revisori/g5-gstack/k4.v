module t(input clk, input rst_n, input a, input [3:0] x, output [3:0] y, output z);
  reg [3:0] r1, r2; reg u1, u2;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin r1 <= 0; r2 <= 0; end else begin r1 <= x; r2 <= x; end
  always @(posedge clk) begin u1 <= a; u2 <= u1 & 1'b0; end
  assign y = a ? r1 : ~r2; assign z = u1 | u2;
endmodule
