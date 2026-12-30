module fa210(input logic [33:1] x, input logic [2:0] j, output logic [33:1] r);
 function automatic logic [33:1] f(input logic [33:1] x, input int k); return (k < 33) ? x[(3-k)*1 +: 1] : 1; endfunction
 assign r = f(~x, 3);
endmodule
