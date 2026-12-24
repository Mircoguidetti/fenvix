module s_8(input clk, input rst, input [7:0] a, input signed [3:0] b, input signed [0:0] c, input signed [12:0] d, input [2:0] i, output reg [7:0] q0, output reg signed [3:0] q1, output reg signed [8:0] q2);
  reg signed [7:0] t0;
  reg [4:0] t1;
  reg [8:0] t2;
  reg [7:0] u0;
  reg signed [11:0] u1;
  always @* begin u0 = (i | a); u1 = (b - c); if (((q1 != b) | (q1[1] << i))) begin u1 = (u1 - u0); end else begin u0[7:4] = ((q1[1] && q1) & (d + u1)); end u0 = i; if (((i ? d[12:11] : 5) ? 4'd15 : c)) begin u1 = (u1 ? q0[1:1] : u0); u1[i +: 2] = ((b[1] | $signed(u1)) + (u1[6:3] + d)); end end
  always @(posedge clk or posedge rst) if (rst) begin q0 <= 182; q1 <= 15; q2 <= 145; end else begin t0 = a; t1 = (u1[i] | q1); t2 = (c < (-3'sd3)); q2[0:0] <= (q0[6:4] < (u0[i] ^ 4'd15)); if (((u1 >= t1) && (t0 + q1))) begin if (((t2 == t0) < (u1 ^ b))) begin if ((4'd12 >= (t1 == $signed(t2)))) begin q1 <= (q1 != q1); q0[i] <= (-3'sd0); end if (i) begin {q0[2:1], q2} <= ((q0[4:2] ? b : q1) | (u1 >= q1)); q1 <= ((u1[i] ? u0 : $signed(t1)) << i); end end end t0 = q1; case (a[5:3]) 3'b010: begin q1[3:2] <= (u1[4:3] < (t2 + u0)); end endcase t0 = ((d << i) < (q1[1] & $signed(t1))); end
endmodule
