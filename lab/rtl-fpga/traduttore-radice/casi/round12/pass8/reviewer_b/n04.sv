module sub_out(output [6:0] o); assign o=7'h12; endmodule
module t(input clk, input en, input rst_n, input iffc, input [7:0] d, output logic [7:0] q, output logic [7:0] c);
 always @(posedge clk) c <= c+1;
 always_ff @(posedge clk iff en) q <= d;
endmodule
