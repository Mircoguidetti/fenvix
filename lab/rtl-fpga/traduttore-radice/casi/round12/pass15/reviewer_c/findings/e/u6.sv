module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
always_comb begin : blk logic [7:0] t; if (en) t = a; o = en ? t : 0; end assign o2 = 0;
endmodule
