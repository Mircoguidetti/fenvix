//C clk=2
module case_32104305(input clk, input [3:0] a, b, c, output [3:0] o);
 function automatic [3:0] f1(input [3:0] x, input [3:0] y); logic [3:0] t; t = (((y == 9) ? 4'd0 : x) & 4'd15); f1 = y; if (!x[3]) begin t[2] = (t < t); if (!f1[2]) begin if (!x[1]) return (y ^ ((x == 8) ? x : 4'd15)); end t = 4'd15; end if ((^t)) return x; endfunction
 logic [3:0] q2; assign q2 = f1(((4'd0 & b) | 4'd0), 4'd15);
 assign o = {q2};
endmodule
