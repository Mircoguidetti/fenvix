module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k; reg [2:0] i;
  always @(posedge clk) begin k <= 4'd1; if (x[0]) k <= 'bx; if (x[1] & x[0]) k <= x; end
  wire [4:0] w = 5'd19; assign o1 = {3'd0, w[x]};
  assign o0 = k;
endmodule
