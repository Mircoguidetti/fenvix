module rr(input clk, input [7:0] d, output reg [63:0] a, b, c, e, f, g, h);
  always @(posedge clk) begin
    a <= d + int'(2.0e9); b <= d + byte'(300.6); c <= d + longint'(1.0e18); e <= d + shortint'(-40000.5); f <= d; g <= d + int'(-3.0e9); h <= d + $rtoi(-7.9);
  end
endmodule
