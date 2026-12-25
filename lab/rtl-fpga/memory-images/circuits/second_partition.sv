// about: a register reads 15 big memories, more than an FPGA can hold: only with the reads moved ahead the compiler can put them in two FPGAs
// image: m0 loadable, m1 loadable, m2 loadable, m3 loadable, m4 loadable, m5 loadable, m6 loadable, m7 loadable, m8 loadable, m9 loadable, m10 loadable, m11 loadable, m12 loadable, m13 loadable, m14 loadable
// second: many.hex many_b.hex
// cycles: 24
// road: moved F=2 NX=2 exchange=30
// early: 1
module second_partition(input clk, input we, input [3:0] a, input [15:0] d, output reg [15:0] total);
  reg [11:0] at0 = 12'd0, at1 = 12'd1, at2 = 12'd2, at3 = 12'd3, at4 = 12'd4, at5 = 12'd5, at6 = 12'd6, at7 = 12'd7, at8 = 12'd8, at9 = 12'd9, at10 = 12'd10, at11 = 12'd11, at12 = 12'd12, at13 = 12'd13, at14 = 12'd14;
  reg [15:0] m0 [0:3999], m1 [0:3999], m2 [0:3999], m3 [0:3999], m4 [0:3999], m5 [0:3999], m6 [0:3999], m7 [0:3999], m8 [0:3999], m9 [0:3999], m10 [0:3999], m11 [0:3999], m12 [0:3999], m13 [0:3999], m14 [0:3999];
  initial begin total = 16'd9; $readmemh("many.hex", m0); $readmemh("many.hex", m1); $readmemh("many.hex", m2); $readmemh("many.hex", m3); $readmemh("many.hex", m4); $readmemh("many.hex", m5); $readmemh("many.hex", m6); $readmemh("many.hex", m7); $readmemh("many.hex", m8); $readmemh("many.hex", m9); $readmemh("many.hex", m10); $readmemh("many.hex", m11); $readmemh("many.hex", m12); $readmemh("many.hex", m13); $readmemh("many.hex", m14); end
  always @(posedge clk) begin total <= total + (m0[at0] ^ m1[at1] ^ m2[at2] ^ m3[at3] ^ m4[at4] ^ m5[at5] ^ m6[at6] ^ m7[at7] ^ m8[at8] ^ m9[at9] ^ m10[at10] ^ m11[at11] ^ m12[at12] ^ m13[at13] ^ m14[at14]);
    at0 <= {8'd0, a ^ 4'd0}; if (we & d[0]) m0[{8'd0, d[15:12]}] <= d + 16'd0;
    at1 <= {8'd0, a ^ 4'd1}; if (we & d[1]) m1[{8'd0, d[15:12]}] <= d + 16'd1;
    at2 <= {8'd0, a ^ 4'd2}; if (we & d[2]) m2[{8'd0, d[15:12]}] <= d + 16'd2;
    at3 <= {8'd0, a ^ 4'd3}; if (we & d[3]) m3[{8'd0, d[15:12]}] <= d + 16'd3;
    at4 <= {8'd0, a ^ 4'd4}; if (we & d[4]) m4[{8'd0, d[15:12]}] <= d + 16'd4;
    at5 <= {8'd0, a ^ 4'd5}; if (we & d[5]) m5[{8'd0, d[15:12]}] <= d + 16'd5;
    at6 <= {8'd0, a ^ 4'd6}; if (we & d[6]) m6[{8'd0, d[15:12]}] <= d + 16'd6;
    at7 <= {8'd0, a ^ 4'd7}; if (we & d[7]) m7[{8'd0, d[15:12]}] <= d + 16'd7;
    at8 <= {8'd0, a ^ 4'd8}; if (we & d[8]) m8[{8'd0, d[15:12]}] <= d + 16'd8;
    at9 <= {8'd0, a ^ 4'd9}; if (we & d[9]) m9[{8'd0, d[15:12]}] <= d + 16'd9;
    at10 <= {8'd0, a ^ 4'd10}; if (we & d[10]) m10[{8'd0, d[15:12]}] <= d + 16'd10;
    at11 <= {8'd0, a ^ 4'd11}; if (we & d[11]) m11[{8'd0, d[15:12]}] <= d + 16'd11;
    at12 <= {8'd0, a ^ 4'd12}; if (we & d[12]) m12[{8'd0, d[15:12]}] <= d + 16'd12;
    at13 <= {8'd0, a ^ 4'd13}; if (we & d[13]) m13[{8'd0, d[15:12]}] <= d + 16'd13;
    at14 <= {8'd0, a ^ 4'd14}; if (we & d[14]) m14[{8'd0, d[15:12]}] <= d + 16'd14;
  end
endmodule
