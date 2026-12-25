//T d_unroll2
module d_unroll2(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] m[4]; always_ff @(posedge clk) m[i[1:0]] <= a; always_comb begin y=0; for (int k=0;k<4;k++) y += m[k]/m[k]; z = m[i[1:0]]/m[i[1:0]]; end
endmodule
