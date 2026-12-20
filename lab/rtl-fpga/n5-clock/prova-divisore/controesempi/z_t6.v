module q(input clk, input c, output [3:0] o0, output reg [3:0] o1);
  reg [3:0] t /* stato; 4 bit */;
  always @(posedge clk) if (c) t <= 4'd4;
  always @(posedge clk) o1 <= o1 + 4'd1;
  assign o0 = t;
endmodule
