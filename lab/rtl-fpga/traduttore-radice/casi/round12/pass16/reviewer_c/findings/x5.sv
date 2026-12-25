module x5(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always @(en or a) if (en) o = a[7:0] + d; else o = 0;
endmodule
