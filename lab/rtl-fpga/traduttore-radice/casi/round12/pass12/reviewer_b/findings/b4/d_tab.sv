//T d_tab
module d_tab(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_comb case (i) 0: y = i/i; 1: y = 3; 2: y = a[2:0]/i; default: y = i/i; endcase assign z = {5'b0,i}/{5'b0,i};
endmodule
