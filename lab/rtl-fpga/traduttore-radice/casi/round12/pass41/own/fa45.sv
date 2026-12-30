module fa45(input logic [31:1] x, input logic [2:0] j, output logic [31:1] r);
 function automatic logic [31:1] f(input logic [31:1] x, input logic [3:0] k); return (k < 7) ? x[k*4 +: 4] : 1; endfunction
 assign r = f(x, 0);
endmodule
