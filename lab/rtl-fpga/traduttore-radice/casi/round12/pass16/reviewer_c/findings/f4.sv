module f4(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [3:0][7:0] m; always_comb begin m = '0; for (int i=0;i<4;i++) if (a[i]) m[i] = m[i] + d; end
 assign o = m[a[5:4]];
endmodule
