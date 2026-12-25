// about: memories so many that a core is too full, and the compiler places them in another way (its second try)
// image: m1 loadable, m2 loadable, q2 loadable
// second: many.hex many_b.hex
// cycles: 16
// road: again F=2 NX=2 L=3 R=64 Rn=8 exchange=1
module second_try(input clk, output [15:0] o0, o1, o2, output [63:0] v0, v1, v2, v3, v4, v5, v6);
  reg [14:0] i = 15'd3;
  reg [15:0] m0 [0:19]; reg [15:0] r0 = 16'd1;
  reg [15:0] m1 [0:13999]; reg [15:0] r1 = 16'd2;
  reg [15:0] m2 [0:6999]; reg [15:0] r2 = 16'd3;
  reg [63:0] q0 [0:1]; reg [63:0] w0 = 64'd1;
  reg [63:0] q1 [0:1]; reg [63:0] w1 = 64'd8;
  reg [63:0] q2 [0:1]; reg [63:0] w2 = 64'd15;
  reg [63:0] q3 [0:1]; reg [63:0] w3 = 64'd22;
  reg [63:0] q4 [0:1]; reg [63:0] w4 = 64'd29;
  reg [63:0] q5 [0:1]; reg [63:0] w5 = 64'd36;
  reg [63:0] q6 [0:1]; reg [63:0] w6 = 64'd43;
  initial begin $readmemh("many.hex", m1); $readmemh("many.hex", m2); end
  initial $readmemh("pair.hex", q2);
  always @(posedge clk) begin i <= i + 15'd5;
    if (r0[0]) m0[i[3:0]] <= r0; r0 <= (r0 + r1) ^ m0[i[3:0]];
    if (r1[0]) m1[i[12:0]] <= r1; r1 <= (r1 + r2) ^ m1[i[12:0]];
    if (r2[0]) m2[i[11:0]] <= r2; r2 <= (r2 + r0) ^ m2[i[11:0]];
    if (i[3]) q0[i[5]] <= w0; w0 <= (w0 ^ q0[i[0]]) + w1;
    if (i[4]) q1[i[6]] <= w1; w1 <= (w1 ^ q1[i[1]]) + w2;
    if (i[5]) q2[i[7]] <= w2; w2 <= (w2 ^ q2[i[2]]) + w3;
    if (i[6]) q3[i[8]] <= w3; w3 <= (w3 ^ q3[i[3]]) + w4;
    if (i[7]) q4[i[9]] <= w4; w4 <= (w4 ^ q4[i[4]]) + w5;
    if (i[8]) q5[i[10]] <= w5; w5 <= (w5 ^ q5[i[5]]) + w6;
    if (i[9]) q6[i[11]] <= w6; w6 <= (w6 ^ q6[i[6]]) + w0;
  end
  assign {o0, o1, o2} = {r0, r1, r2};
  assign {v0, v1, v2, v3, v4, v5, v6} = {w0, w1, w2, w3, w4, w5, w6};
endmodule
