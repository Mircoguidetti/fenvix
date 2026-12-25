module a5(input clk, input [3:0] req, output reg [3:0] gnt, output [1:0] idx, output idle, output [3:0] mask_n, output one);
  reg [3:0] m; initial m = 4'b1110; wire [3:0] q = req & m; assign mask_n = ~m; assign idle = ~|req; assign one = 1'b1;
  always @* begin gnt = 4'b0001; if (q[1]) gnt = 4'b0010; else if (q[2]) gnt = 4'b0100; else if (q[3]) gnt = 4'b1000; end
  assign idx = {gnt[3] | gnt[2], gnt[3] | gnt[1]};
  always @(posedge clk) m <= {gnt[2:0], gnt[3]} | 4'b1000;
endmodule
