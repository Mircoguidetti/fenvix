module fa1005(input logic [36:-3] x, input logic [2:0] j, output logic [36:-3] r);
 function automatic logic [36:-3] f(input logic [36:-3] x, input logic signed [5:0] k); return (k < 10) ? x[k*4+1] : 1; endfunction
 assign r = f(~x, j);
endmodule
