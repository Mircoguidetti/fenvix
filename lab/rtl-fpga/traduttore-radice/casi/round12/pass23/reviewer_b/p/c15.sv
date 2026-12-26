module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction logic [7:0] q; always_comb case(a) f(9): y=1; f(1): y=2; default: y=0; endcase assign r=a==3?1:a==1?2:0;

endmodule
