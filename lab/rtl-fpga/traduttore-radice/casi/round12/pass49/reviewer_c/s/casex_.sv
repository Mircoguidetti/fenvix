//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin casex (a[2:0]) 3'b1xx: y = 1; 3'b01x: y = 2; default: y = 3; endcase z = 0; end
endmodule
