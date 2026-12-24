module q06_casez_true(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) casez (1'b1) a[0]: q <= 1; a[1]: q <= 2; |a: q <= 3; default: q <= 5; endcase endmodule
