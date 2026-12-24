module min6(input clk, input [2:0] n, output reg [7:0] c, output [7:0] o);
  integer i; wire [7:0] cc = c; assign o = cc;
  always @(posedge clk) for (i = 0; i < n; i = i + 1) c <= cc + 1;
endmodule
