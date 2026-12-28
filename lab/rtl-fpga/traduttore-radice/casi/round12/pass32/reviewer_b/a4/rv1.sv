module rv1(input clk, input [31:0] a,b, output logic [31:0] r); always_ff @(posedge clk) r=32'((64'(signed'(a))*64'(signed'(b)))>>32); endmodule
