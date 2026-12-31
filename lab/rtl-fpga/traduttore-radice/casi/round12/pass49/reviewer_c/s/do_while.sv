//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin int i; i = 0; do begin i++; end while (i < 8 && !a[i % 8]); y = 8'(i); z = 0; end
endmodule
