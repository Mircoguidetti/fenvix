module f1(input clk, input [1:0] sel, input tst, input ck2, input [7:0] d, output logic [7:0] q); wire c = sel == 0 ? clk : sel == 1 ? ck2 : tst; always_ff @(posedge c) q <= d; endmodule
