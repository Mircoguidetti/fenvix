module sub(input clk, input [2:0] a, output [7:0] q); reg [7:0] m [8]; assign q = m[a]; endmodule module u5(input clk, input [2:0] a, input b, output [7:0] o); sub s(clk, a, o); endmodule
