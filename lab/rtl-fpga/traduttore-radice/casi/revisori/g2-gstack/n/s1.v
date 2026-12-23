module q(input clk, input rst_n, input [3:0] x, output [3:0] o, output [3:0] p);
  wire rst = ~rst_n; reg [3:0] r; reg [3:0] st = 0;
  always @(posedge clk or posedge rst) if (rst) r <= 4'd5; else r <= x;
  always @(posedge clk) st <= st + r;
  assign o = r; assign p = st;
endmodule
