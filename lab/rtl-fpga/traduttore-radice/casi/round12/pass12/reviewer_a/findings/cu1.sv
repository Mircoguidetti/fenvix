module dec(input [1:0] sel, output reg [3:0] y); always @(sel) case (sel) 0: y = 1; 1: y = 2; 2: y = 4; default: y = 8; endcase endmodule
module cu1(input clk, input [3:0] a, output [3:0] y); wire [3:0] d; dec u(.sel(2'b01), .y(d)); assign y = a ^ d; endmodule
