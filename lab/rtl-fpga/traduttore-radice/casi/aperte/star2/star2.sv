module q(input clk, input en, input [3:0] d, output reg [3:0] r, output [3:0] u2);
 reg [3:0] u;
 always @(*) u = 4'd6;
 assign u2 = u;
 always @(posedge clk) if (en) r <= d ^ u;
endmodule
