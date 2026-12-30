module fa104(input logic [4:0] x, input logic [2:0] j, output logic [4:0] r);
 function automatic logic [4:0] f(input logic [4:0] x, input logic signed [5:0] k); return x[k +: 2]; endfunction
 assign r = f(x, 0);
endmodule
