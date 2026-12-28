module rv2(input clk, input [31:0] a,b, input c, output logic [31:0] r); always_comb begin r=0; if(c) r=c?$signed(a)/$signed(b):'1; end endmodule
