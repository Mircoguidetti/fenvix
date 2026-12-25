module w6(input clk, input [4:0] a, output [2:0] o, output [1:0] p);
 // verilator lint_off SELRANGE
 assign o = a[0:2]; assign p = a[1:2];
endmodule
