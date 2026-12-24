module s_35(input clk, input rst, input [7:0] a, input [3:0] b, input [0:0] c, input [12:0] d, input [2:0] i, output reg signed [7:0] q0, output reg [3:0] q1, output reg [8:0] q2);
  reg signed [7:0] t0;
  reg [15:0] t1;
  reg signed [8:0] t2;
  reg signed [7:0] u0;
  reg [11:0] u1;
  initial begin q0 = 96; q1 = 10; q2 = 255; end
  always @* begin u0 = (a + c); u1 = (!(i)); u1 = ((q1[2:2] ? d : i) | (u0[i] + u1)); u0[6:6] = ((u1 | i) - (q1[3:2] || $signed(q0))); u1[i] = (i ? (|(u1[6:4])) : (q0 | c)); end
  always @(negedge clk) begin t0 = u1; t1 = (^(q2)); t2 = (q0[i] != q0); t0 = ((t1[i] + u0) < ((-3'sd1) & i)); t0 = (t0 == (a[2:2] >> i)); q0 <= q0 + ((u0 < (-3'sd1)) < d); casez (b) 4'b100?: begin begin {t2[8:1], t0} = 12; t1[i ^ 1] = (t2 + (&(q1))); end end 4'b?011: begin t1 -= (q2[8:0] | t1[i]); end 4'b??01: begin case (b) 4'b1000: begin t2[6:4] = ((&(t1[i])) < $signed(t2)); end 4'b0001: begin t2 = ((t1[i] | c) < t1[i]); end endcase end 4'b0011: begin {t0[2:1], t2} = (-3'sd3); end endcase t2[b[1:0]] = ((4'd8 >= t1) >> i); end
endmodule
