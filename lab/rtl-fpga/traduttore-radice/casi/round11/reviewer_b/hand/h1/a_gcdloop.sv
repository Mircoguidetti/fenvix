//C clk=2
module a_gcdloop(input [3:0] a0, input [3:0] b0, output reg [3:0] g);
 reg [3:0] a, b, t; integer i; always @* begin a = a0; b = b0; for (i = 0; i < 8; i = i + 1) if (b != 0) begin t = b; b = a % b; a = t; end g = a; end
endmodule
