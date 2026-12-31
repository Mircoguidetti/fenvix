//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb begin case (a) inside [0:9]: y = 1; [10:99], 200: y = 2; 8'b11??_0000: y = 3; default: y = 0; endcase z = 0; end
endmodule
