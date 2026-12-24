//C clk=2
module b_xcase(input clk, input [3:0] s, output reg [3:0] y, output reg [3:0] c, output e);
 always @* begin y = 0; casex (s) 4'b1x0x: y = 1; 4'bxx11: y = 2; 4'b0???: y = 3; default: y = 4; endcase end
 always @(posedge clk) case (s) 4'b1x00: c <= 1; 4'b0z11: c <= 2; default: c <= s; endcase assign e = s === 4'b1x0x;
endmodule
