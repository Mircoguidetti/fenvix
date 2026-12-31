//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin logic [7:0] x; x = a; y = 0; while (x != 0) begin x &= x - 1; y++; end z = 0; end
endmodule
