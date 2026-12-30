module fa1200(input logic [30:0] x, input logic [2:0] j, output logic [30:0] r);
 function automatic logic [30:0] f(input logic [30:0] x, input int k); return x[k*8-1]; endfunction
 function automatic logic [30:0] h(input logic [30:0] x, input int m); return f(x, m+1) ^ f(x, 0); endfunction assign r = h(x, j);
endmodule
