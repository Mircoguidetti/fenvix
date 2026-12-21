module q(input clk, input c, output [3:0] o0, output [3:0] o1);
  /*logic [3:0] t;*/ logic [3:0] t;
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) t <= 4'd4;
  always_ff @(posedge clk) p <= p + 4'd1;
  assign o0 = t; assign o1 = p;
endmodule
