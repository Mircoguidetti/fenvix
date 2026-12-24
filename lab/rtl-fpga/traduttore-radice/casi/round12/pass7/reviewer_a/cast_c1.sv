module t(input clk, input [7:0] a, b, output logic [63:0] y);   // a mask of 32 bits made from a comparison, in the low half
 wire [31:0] m = -32'(a < b); assign y = {32'd0, m};
endmodule
