module q(input clk, input rst_n, input [3:0] x, output [7:0] o0, output [3:0] o1);
  logic [1:0][3:0] cfg; reg [3:0] z = 4'd0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cfg <= 8'hA5;
  always @(posedge clk) z <= x;
  assign o0 = cfg; assign o1 = z;
endmodule
