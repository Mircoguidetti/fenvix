module fa201(input logic [8:1] x, input logic [2:0] j, output logic [8:1] r);
 function automatic logic [8:1] f(input logic [8:1] x, input int k); return (k < 2) ? x[k*3-1 +: 3] : 1; endfunction
 assign r = f(x, 2'(j));
endmodule
