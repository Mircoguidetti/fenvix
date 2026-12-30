module fa1100(input logic [1:-3] x, input logic [2:0] j, output logic [1:-3] r);
 function automatic logic [1:-3] f(input logic [1:-3] x, input int k); return x / (k & 3); endfunction
 assign r = f(~x, 3) ^ f(x, 0);
endmodule
