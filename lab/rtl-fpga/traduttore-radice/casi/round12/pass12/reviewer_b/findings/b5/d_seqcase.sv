//T d_seqcase
module d_seqcase(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb unique case (i) inside [0:2]: begin y=a; z=1; end 3,4: begin y=b; z=2; end default: begin y=0; z=3; end endcase
endmodule
