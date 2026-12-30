module fa121(input logic [4:-3] x, input logic [2:0] j, output logic [4:-3] r);
 function automatic logic [4:-3] f(input logic [4:-3] x, input logic signed [5:0] k); return (k > 1) ? x[(3-k)*2 +: 2] : 1; endfunction
 always_comb begin r = 0; for (int i = 0; i < 7; i++) r ^= f(~x, i); end
endmodule
