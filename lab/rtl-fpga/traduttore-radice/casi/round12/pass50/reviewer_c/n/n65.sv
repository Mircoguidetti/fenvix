module n65 (input logic clk, input logic [1:0] b, i, input logic d, input logic [3:0][3:0][1:0][5:0] t, output logic [5:0] z);
always_comb z = (b < 2) ? t[i][b][1'(b + d)] : 6'(d);
endmodule
