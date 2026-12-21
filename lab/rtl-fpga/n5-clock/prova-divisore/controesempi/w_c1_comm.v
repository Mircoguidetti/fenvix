module q(input clk, input c, output [3:0] o0, output [3:0] o1);
  /*reg [3:0] t;*/ reg [3:0] t;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) t <= 4'd4; p <= p + 4'd1; end
  assign o0 = t; assign o1 = p;
endmodule
