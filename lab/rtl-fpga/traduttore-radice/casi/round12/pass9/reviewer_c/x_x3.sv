module dec(input clk, input [1:0] s, input [7:0] a, output logic [7:0] q);
 always_ff @(posedge clk) unique case (s) 0: q <= a; 1: q <= ~a; 2: q <= a + 1; endcase
endmodule
module x3(input clk, clk2, input [1:0] s, input [7:0] a, output [7:0] q, r); dec d(.*); dec e(clk2, s, a, r); endmodule
