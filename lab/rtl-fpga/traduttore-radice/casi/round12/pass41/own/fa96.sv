module fa96(input logic [32:1] x, input logic [2:0] j, output logic [32:1] r);
 function automatic logic [32:1] f(input logic [32:1] x, input int k); logic [32:1] t; t = x; t[k*3 +: 3] = '1; return t; endfunction
 assign r = f(x, {1'b0,j});
endmodule
