module sub(input e, input [7:0] d, inout [7:0] w); assign w = e ? d : 8'bz; endmodule
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
wire [7:0] w; sub u(en, a[7:0], w); assign w = en ? 8'bz : b[7:0]; assign y = w;
endmodule
