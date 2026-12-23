module q(input clk, input we, input [3:0] a, output [3:0] o0, output [15:0] o1);
  reg [3:0] h = 4'd6;
  reg [15:0] c = 16'd0;
  always @(posedge clk) if (we && a == 4'd9 && c > 16'd5000) h[1:0] <= a[1:0];
  always @(posedge clk) if (we && a == 4'd3 && c > 16'd5000) h[3:2] <= a[3:2];
  always @(posedge clk) c <= c + 16'd1;
  assign o0 = (c == 16'd4000) ? h : 4'd0; assign o1 = c;
endmodule
