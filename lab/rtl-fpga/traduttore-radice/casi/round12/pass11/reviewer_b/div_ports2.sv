module dv #(parameter W=8)(input logic [W-1:0] a, b, output logic [W-1:0] q); assign q = a / b; endmodule
module t(input logic clk, input logic [7:0] x, output logic [7:0] y);
 dv #(8) u(.a(x), .b(x), .q(y));
endmodule
