module rv3(input clk, input [31:0] a, input [4:0] o, input c, output logic [31:0] r); always_comb begin r=c?$signed(a)>>>o:a>>o; end endmodule
