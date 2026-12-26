
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function automatic logic [7:0] f(input logic [7:0] x); int n; n=x; if (n[0]) return n; return n[7:1]; endfunction assign g=f(a); assign h=a[0]?a:a[7:1];
endmodule
