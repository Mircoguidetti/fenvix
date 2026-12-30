module s14(input clk, input [7:0] a, output reg [7:0] y); // event control in the middle / two processes one memory port
 reg [7:0] m [0:15]; always @(posedge clk) m[a[3:0]] <= a; always @(negedge clk) y <= m[a[7:4]]; endmodule
