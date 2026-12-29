module q1(input logic [31:0] a, input logic d, output logic [8:1] w); always_comb begin w='0; w[(a==32'h12345679)?0:4]=d; end endmodule
