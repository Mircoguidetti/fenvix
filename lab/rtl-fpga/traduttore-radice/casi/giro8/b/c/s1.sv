module s1 #(parameter PA = 4'd9, parameter signed PB = 4'd9, parameter signed [3:0] PC = 9, parameter [3:0] PD = -4'sd3, parameter PE = -4'sd3, parameter integer PF = -5, parameter int unsigned PG = 7)
 (input clk, input signed [7:0] e, f, input [7:0] d, input a, output reg [31:0] q0, q1, q2, q3);
  typedef enum logic signed [3:0] {E0 = -4'sd2, E1 = 4'sd3} en_t; typedef enum {F0 = -2, F1 = 3} fn_t; typedef enum logic [3:0] {G0 = 4'd14, G1 = 4'd3} gn_t;
  function signed [7:0] fs(input [7:0] z); fs = z; endfunction
  function [7:0] fu(input signed [7:0] z); fu = z; endfunction
  function integer fi(input [7:0] z); fi = z - 9; endfunction
  wire signed sb = a;
  genvar gi;
  generate for (gi = 0; gi < 3; gi = gi + 1) begin : g always @(posedge clk) q3[gi] <= e > gi - 1; end endgenerate
  always @(posedge clk) begin
    q0[0] <= $countones(d) > e; q0[1] <= $clog2(d) > e; q0[2] <= $bits(d) > e; q0[3] <= $onehot(d) > e;
    q0[4] <= PA > e; q0[5] <= PB > e; q0[6] <= PC > e; q0[7] <= PD > e; q0[8] <= PE > e; q0[9] <= PF > e; q0[10] <= PG > e;
    q0[11] <= E0 > e; q0[12] <= F0 > e; q0[13] <= G0 > e; q0[14] <= fs(d) > e; q0[15] <= fu(d) > e; q0[16] <= fi(d) > e;
    q0[17] <= int'(d) > e; q0[18] <= byte'(d) > e; q0[19] <= 5'(f) > e; q0[20] <= 5'(d) > e; q0[21] <= sb > e; q0[22] <= sb >= e[7];
    q0[23] <= (a ? e : f) > e; q0[24] <= (a ? e : d) > f; q0[25] <= (e >>> d[1:0]) > f; q0[26] <= (e <<< d[1:0]) > f; q0[27] <= (d >>> 1) > f;
    q0[28] <= -e > f; q0[29] <= ~e > f; q0[30] <= +e > f; q0[31] <= (e & d) > f;
    q1[0] <= PA[2:0] > e; q1[1] <= PB[3:0] > e; q1[2] <= PF[7:0] > e; q1[3] <= E0[3:0] > e; q1[4] <= (e + 1) > f; q1[5] <= (e + 1'b1) > f; q1[6] <= (e + 8'd1) > f; q1[7] <= e > '1; q1[8] <= e > '0; q1[9] <= e > 'sd1; q1[10] <= e > 'd1; q1[11] <= e > 'h1; q1[12] <= e > 1; 
    q1[13] <= (e * f) > f; q1[14] <= (e / 3) > f; q1[15] <= (e % 3) > f; q1[16] <= (e ** 2) > f; q1[17] <= {e} > f; q1[18] <= {1{e}} > f; q1[19] <= (e == f) > f; q1[20] <= !e > f; q1[21] <= &e > f; q1[22] <= $signed(d) > f; q1[23] <= signed'(d) > f; q1[24] <= $unsigned(e) > f;
    q1[25] <= 1'b0; q1[31:26] <= 0;
    q2 <= 0; q3[31:3] <= 0;
  end
endmodule
