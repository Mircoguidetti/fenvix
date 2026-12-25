module x4(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always @(a) o = a[7:0] + d;
endmodule
