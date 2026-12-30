module z10(input clk, input [3:0] op, input [15:0] a, b, output reg [15:0] y, output reg z); // incomplete case w/ x default assign and casex
 always @* begin z = 1'bx; casex (op) 4'b1xxx: begin y = a + b; z = y == 0; end 4'b01xx: y = a - b; 4'b001x: y = {16{op[0]}} & a; default: y = 16'hxxxx; endcase end endmodule
