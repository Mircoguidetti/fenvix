module q04_casez_wide_sel(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) casez (a + 5'd3) 5'b1????: q <= 1; 4'b01??: q <= 2; 4'sb1??0: q <= 3; default: q <= 5; endcase endmodule
