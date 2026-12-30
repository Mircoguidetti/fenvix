module d4(input clk, input en, input [7:0] d, output logic [7:0] q); wire gc; reg l; always @(clk or en) if (!clk) l = en; and (gc, clk, l); always @(posedge gc) q <= d; endmodule
