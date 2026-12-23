module q(input clk, input [3:0] d, input [1:0] s, output [3:0] o, output [3:0] o2, output [3:0] o3);
  reg [3:0] a, b, c;
  always @(posedge clk) unique case (s) 2'd0: a <= d; 2'd1: a <= ~d; endcase
  always @(posedge clk) priority case (s) 2'd0: b <= d; 2'd1: b <= ~d; endcase
  always @(posedge clk) unique if (s==0) c <= d; else if (s==1) c <= ~d;
  assign o = a; assign o2 = b; assign o3 = c;
endmodule
