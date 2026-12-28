module rv4(input clk, input [31:0] a, output logic [31:0] r); always_comb begin r=32'($signed(a)<$signed(5)); end endmodule
