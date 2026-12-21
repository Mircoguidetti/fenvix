module q(input clk, input c, output [3:0] o0, output [3:0] o1);
  localparam [3:0] \k//x = 4'd0;
  reg [3:0] t, y = \k//x ;
  generate if (1) begin : g
  reg [3:0] t;
  always @(posedge clk) t <= t + 4'd1;
  end endgenerate
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t; assign o1 = g.t ^ y;
endmodule
