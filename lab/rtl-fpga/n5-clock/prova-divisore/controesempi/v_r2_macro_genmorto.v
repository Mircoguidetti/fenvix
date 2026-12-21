`define U u
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] `U; if (0) begin : g wire [3:0] w; assign w = u; end
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) u <= 4'd4; p <= p + x; end
  assign o0 = u; assign o1 = p;
endmodule
