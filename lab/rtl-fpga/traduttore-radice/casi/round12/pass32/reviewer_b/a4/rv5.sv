module rv5(input clk, input [31:0] a,b, output logic [31:0] r); always_comb  r=32'($signed(a)<$signed(b)) ; endmodule
