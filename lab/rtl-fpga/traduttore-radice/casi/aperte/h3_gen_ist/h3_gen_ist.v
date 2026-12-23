module s(input clk, input [3:0] x, output [3:0] y); reg [3:0] k; always @(posedge clk) k <= x + 4'd1; assign y = k; endmodule
module q(input clk, input [3:0] x, output [3:0] o0);
  genvar i; wire [3:0] a, b;
  generate for (i = 0; i < 2; i = i + 1) begin : f
    wire [3:0] y; s u(.clk(clk), .x(x + i[3:0]), .y(y));
  end endgenerate
  assign o0 = f[0].y ^ f[1].y;
endmodule
