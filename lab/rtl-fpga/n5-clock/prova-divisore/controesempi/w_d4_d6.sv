module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
  reg [3:0] k = 4'd0;
  /*xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx*/ reg [3:0] b = 4'd0; always @(posedge clk or negedge rst_n) begin : blk automatic logic [3:0] w; if (!rst_n) begin w = 4'd0; k <= w; end else begin w = x; k <= w; end end
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= b + x;
  assign o0 = b; assign o1 = k;
endmodule
