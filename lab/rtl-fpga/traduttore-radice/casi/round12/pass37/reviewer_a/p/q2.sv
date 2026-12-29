module q2(input logic [3:0] a, input logic d, output logic [8:1] w); always_comb begin w='0; w[(a==4'h9)?0:4]=d; end endmodule
