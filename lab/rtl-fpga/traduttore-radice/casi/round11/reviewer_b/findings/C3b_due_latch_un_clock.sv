//C clk=2
module u_msl(input clk, input [7:0] d, input en, output reg [7:0] m, output reg [7:0] s); always_latch if (!clk) m = d; always_latch if (clk & en) s = m; endmodule
