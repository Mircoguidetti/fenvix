module q(input clk, input en, input [3:0] d, output reg [3:0] r, output [3:0] u2);
 reg [3:0] u, t; reg k; integer i;
 always @(*) begin u = 4'd6; t = u + 4'd1; end
 always @(*) k <= 1'b1;
 assign u2 = u^t^{3'd0,k};
endmodule
