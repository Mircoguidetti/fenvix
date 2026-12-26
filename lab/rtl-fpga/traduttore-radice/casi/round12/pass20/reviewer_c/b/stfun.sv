module t_stfun(input clk, input [7:0] a, output logic [7:0] o);
 function [7:0] cnt(input [7:0] x); logic [7:0] n = 0; for (int i=0;i<8;i++) n = n + x[i]; return n; endfunction
 always_ff @(posedge clk) o <= cnt(a); endmodule
