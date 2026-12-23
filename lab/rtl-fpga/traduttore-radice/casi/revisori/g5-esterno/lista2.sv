module q(input clk, input en, input [3:0] d, output reg [3:0] y, output reg [3:0] r);
 always @(en) y = d;
 always @(posedge clk) r <= y;
endmodule
