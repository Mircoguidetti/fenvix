module c_hard_indexes_4(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [3:0] q0, output reg [1:0] q1, output reg [19:0] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [8:20] x0;
  en x1 [4:0];
  reg [0:19] x2;
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    x0 <= d;
    q0 <= x0[by +: 4];
    x1[((i3u - 1) - (d[9] ? (i3u ^ i5s) : fp[i6s]))] <= en'(d[1:0]);
    q1 <= x1[0 + (d[23:16] % 5)];
    x2 = d; x2[i2u] = d[40]; x2[i2u + 1] = d[41]; x2[i5s] = ~x2[i5s];
    q2 <= x2;
  end
endmodule
