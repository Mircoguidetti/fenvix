module q(input clk, input a, b, en, input [3:0] d, output [3:0] y0, y1, output reg [3:0] y5, output [7:0] y6, output [3:0] y7, output y8);
 assign y0 = {<<{d}};
 assign y1 = $countones(d);
 always @(posedge clk) y5 <= d;
 assign y6 = d ** 2;
 assign y7 = d inside {4'd1, [4'd5:4'd7]} ? 4'd3 : 4'd2;
 assign y8 = d ==? 4'b1?0?;
endmodule
