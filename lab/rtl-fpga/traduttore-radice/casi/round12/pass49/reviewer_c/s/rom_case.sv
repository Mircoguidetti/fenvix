//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
always_comb case (s) 0: y = 8'h12; 1: y = 8'h34; 2: y = 8'h56; 3: y = 8'h78; 4: y = 8'h9a; default: y = 0; endcase assign z = 0;
endmodule
