
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic int cnt(input [7:0] x); cnt=0; foreach (x[i]) cnt+=x[i]; endfunction assign g=cnt(a)*16+cnt(b); assign h=$countones(a)*16+$countones(b);
endmodule
