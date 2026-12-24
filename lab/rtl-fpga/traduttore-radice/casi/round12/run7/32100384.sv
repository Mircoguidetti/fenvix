//C clk=2
module case_32100384(input clk, input [7:0] a, b, c, output [15:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = y; f1 = x; if (!y[5]) begin if (f1[1]) begin begin : blk2 f1[2] = !y[7]; t[2] = y[4]; end f1 = (((x == 62) ? x : f1) ^ (x - 8'd126)); if (t[6]) begin if ((x == 49)) begin f1 = {8{f1[0]}}; f1[4] = !f1[7]; t[2] = (f1 < t); end end end t = {8{!y[7]}}; end endfunction
 logic [7:0] q3; always_ff @(posedge clk) q3 <= f1({8{c[2]}}, (c + (b - 8'd0)));
 function automatic [7:0] f4(input [7:0] x, input [7:0] y); logic [7:0] t; t = 8'd0; f4 = (8'd122 & ((^y) ? y : y)); if (!t[1]) begin if (t[3]) begin t = y; return t; end end if (t[3]) begin f4 = t; return t; end if (!t[7]) return x; if ((y == 208)) return {8{(y == 200)}}; endfunction
 logic [7:0] q5; assign q5 = f4(((q3 == 131) ? c : 8'd255), a);
 assign o = {q3, q5};
endmodule
