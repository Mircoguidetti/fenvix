module q08_casez_x_item(input clk, input [2:0] a, output reg [3:0] q); always @(posedge clk) casez (a) 3'b?x0: q <= 1; 3'bz1x: q <= 2; 3'b??0: q <= 3; default: q <= 5; endcase endmodule
