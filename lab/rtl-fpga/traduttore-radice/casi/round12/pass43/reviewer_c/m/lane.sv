package lp; localparam logic [63:0] KEY = 64'h0123456789abcdef;
 function automatic logic [7:0] lane(input logic [63:0] x, input int i); return x[i*8 +: 8]; endfunction
 function automatic int unsigned lat(input int unsigned op); int unsigned t [4]; t = '{1, 3, 5, 9}; return t[op]; endfunction
endpackage
module lane import lp::*; #(parameter logic [7:0] K0 = lane(KEY, 7))(input logic clk, input logic [63:0] d, output logic [63:0] q);
 always_ff @(posedge clk) for (int i = 0; i < 8; i++) q[i*8 +: 8] <= lane(d, i) ^ K0;
endmodule
