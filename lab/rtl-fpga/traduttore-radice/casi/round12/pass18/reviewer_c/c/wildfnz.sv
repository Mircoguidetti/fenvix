module t(input clk, input [3:0] a, input [1:0] i, output logic h);
 function automatic logic hit(input [3:0] v, input logic [3:0] m); casez (v) m: return 1; default: return 0; endcase endfunction assign h = hit(a, 4'b1??0); endmodule
