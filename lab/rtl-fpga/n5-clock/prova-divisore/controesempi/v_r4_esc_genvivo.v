module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] \u ; if (1) begin : g reg [3:0] u;
    always @(posedge clk) u <= u + x;
  end
  always @(posedge clk) if (c) u <= 4'd4;
  assign o0 = u; assign o1 = g.u;
endmodule
