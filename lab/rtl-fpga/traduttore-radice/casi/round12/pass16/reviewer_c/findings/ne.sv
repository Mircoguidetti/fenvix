module ne(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; always_ff @(posedge clk) m[a[2:0] + 1]++;
 assign o = m[a[5:3]] ^ d;
endmodule
