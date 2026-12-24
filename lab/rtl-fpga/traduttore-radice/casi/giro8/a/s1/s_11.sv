module s_11(input clk, input rst, input signed [7:0] a, input [3:0] b, input signed [0:0] c, input signed [12:0] d, input signed [2:0] i, output reg signed [7:0] q0, output reg [19:0] q1, output reg signed [8:0] q2);
  reg [7:0] t0;
  reg [15:0] t1;
  reg signed [8:0] t2;
  reg [7:0] u0;
  reg signed [11:0] u1;
  always @* begin u0 = (b ^ 15); u1 = a; u1 = $signed(u0); u0[b[1:0]] = (($signed(u0) < u1) - (q1 ^ q1)); u0 = (^(d[i])); end
  always @(negedge clk or posedge rst) if (rst) begin q0 <= 99; q1 <= 375511; q2 <= 295; end else begin t0 = (c + q1); t1 = (d ^ a[1:0]); t2 = (q0 + (-3'sd1)); t2[7:5] = i; t1[b] = ((^(u1)) >> i); t2 = (u1[6:5] >>> i); {t1[7:1], t2} = ((t0 - u0) != (u0 + q1)); q1 <= ((t1 << i) ? u1 : ($signed(t2) || u1)); end
endmodule
