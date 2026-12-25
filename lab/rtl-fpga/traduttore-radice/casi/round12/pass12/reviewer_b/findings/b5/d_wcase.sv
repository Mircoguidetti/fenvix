//T d_wcase
module d_wcase(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb casex ({a[1:0],i}) 5'b1x_xx1: y=1; 5'b0?_1??: y=2; default: y=3; endcase assign z=0;
endmodule
