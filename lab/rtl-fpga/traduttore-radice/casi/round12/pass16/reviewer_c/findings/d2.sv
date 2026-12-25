module d2(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 wire [7:0] w = a[7:0]; assign w = d;
 assign o = w;
endmodule
