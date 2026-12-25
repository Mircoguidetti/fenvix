module s1(input clk, input [3:0] d, output reg [3:0] o, output reg z, output p); 
  reg dw = 0; always @(posedge clk) dw = ~dw; wire [3:0] w = 8; wire b, a; assign b = 1 | a; assign a = 1 & b; wire [3:0] x = {w[3:1], a};
  always @(posedge dw) begin o = $sampled(x); z = $sampled(b); end assign p = b;
endmodule
module s2(input clk, input [3:0] d, output reg [3:0] o, output reg z, output p); 
  reg dw = 0; always @(posedge clk) dw = ~dw; wire [3:0] w = 8; wire b=1; wire [3:0] x = {w[3:1], b};
  always @(posedge dw) begin o = $sampled(x); z = $sampled(b); end assign p = b;
endmodule
module s3(input clk, input sel, output reg z, output p); 
  reg dw = 0; always @(posedge clk) dw = ~dw; wire b, a; assign b = 1 | a; assign a = sel & b; 
  always @(posedge dw) z = $sampled(a); assign p = b;
endmodule
