module s6s(input [3:0] i, output [3:0] o); assign o = i; endmodule
module s6(input clk, input [3:0] a, output [3:0] y, z); wire [3:0] n; s6s u(.i(n), .o(y)); assign z = n | a; endmodule
