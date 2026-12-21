module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  logic [3:0] \u ; if (0) begin : g wire [3:0] w; assign w = (u); end
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) u <= 4'd4;
  always @(posedge clk) p <= p + x;
  assign o0 = u; assign o1 = p;
endmodule
