module h12_casez_const_sel(input clk, input [1:0] a, output reg [3:0] q); always @(posedge clk) casez ({a, 1'bz}) 3'b0?1: q <= 1; 3'b100: q <= 2; default: q <= 3; endcase endmodule
