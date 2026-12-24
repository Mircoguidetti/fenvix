//C clk=2
module a_latch2(input clk, input [7:0] d, input en, output reg [7:0] m, output reg [7:0] s);
 always @* if (!clk) m = d; always @* if (clk & en) s = m;
endmodule
