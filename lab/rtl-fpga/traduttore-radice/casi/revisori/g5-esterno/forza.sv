module q(input clk, input [3:0] d, output [3:0] y, output reg [3:0] r2);
 reg [3:0] r; wire [3:0] w = r + 4'd1;
 always @(posedge clk) r <= d;
 always @(posedge clk) r2 <= w;
 assign y = w;
endmodule
