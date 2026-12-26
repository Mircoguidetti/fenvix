module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction logic [7:0] m[f(9)]; always_comb begin foreach(m[k]) m[k]=a; y=0; foreach(m[k]) y=y+m[k]; end assign r=a*3;

endmodule
