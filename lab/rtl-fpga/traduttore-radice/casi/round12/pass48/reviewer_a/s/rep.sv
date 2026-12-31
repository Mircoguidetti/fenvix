
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
assign y = {{16{a[15]}}, a[15:0]} + {4{b[7:0]}};
endmodule
