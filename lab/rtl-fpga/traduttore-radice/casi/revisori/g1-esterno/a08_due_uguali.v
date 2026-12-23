module q(input clk, input we, input [3:0] a, output [3:0] o, output [3:0] p);
  reg [3:0] h = 4'd1, k = 4'd2;
  always @(posedge clk) if (we) begin h <= a; k <= a; end
  assign o = h; assign p = k;
endmodule
