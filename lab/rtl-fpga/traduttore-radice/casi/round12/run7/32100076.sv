//C clk=2
module case_32100076(input clk, input [7:0] a, b, c, output [7:0] o);
 function automatic [7:0] f1(input [7:0] x, input [7:0] y); logic [7:0] t; t = (y & (y - 8'd138)); f1 = x; if (y[4]) begin if ((f1 == 14)) begin t = (!f1[3] ? {8{y[5]}} : (x[5] ? t : x)); return y; end f1 = ((^x) ? 8'd255 : (f1 - f1)); f1[1] = t[3]; end f1[4] = (^t); if (f1[6]) return x; f1[7] = f1[2]; endfunction
 logic [7:0] q2; assign q2 = f1((((a == 89) ? a : 8'd228) | (a ^ c)), 8'd255);
 assign o = {q2};
endmodule
