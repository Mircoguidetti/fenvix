module case_3034(input clk, e, input [7:0] x, y, z, output logic [159:0] o);
  typedef struct packed { logic [3:0] hi; logic [7:0] lo; } pair_t;
  function automatic [7:0] f(input [7:0] a, b); f = a + b; f[3:0] = b[7:4]; endfunction
  logic b00;
  logic [15:0] w01;
  logic [3:0] k10 [0:1][0:2];
  logic [3:0][3:0] p11;
  logic b12;
  always @(posedge clk) begin
    
    if (x[0]) begin  w01 <= x; end
    b00 <= z;
  end
  always @(posedge clk) begin
    
    if (e) begin  b12 <= ~y; end
    if ((p11[z[3:0] +: 3]) == (8'd93)) begin if (x[0]) begin if (x[0]) begin b12 = ~y; p11[y[1:0]][2] = 8'd115; end else begin p11[x[1:0]] = (z[2] ? e : p11[13:4]); end if (y[1]) begin p11[3 +: 4] = x[3:0]; k10[1][y[1:0]][3] <= (e + 8'd174); p11[z[2:0] +: 3] = e; end k10[z[0:0]][2'(z + 1)][2:0] = b12; end else begin if (x[0]) begin k10[1][x[1:0]][3:1] = k10[1][2'(z + 1)][x[1:0] -: 1]; end else begin p11[6:4] = b12; b12 <= k10[x[0:0]][1][2:1]; p11[z[1:0]][y[1:0]] = (|(~y) ? (x[3:0] + x) : x); end end if (e) begin  k10[y[0:0]][y[1:0]] = y; end b12 <= p11[2 +: 1]; {p11[y[2:0] +: 2], k10[0][z[1:0]][x[1:0]]} <= {(w01 | k10[x[0:0]][z[1:0]][2:0]), b12}; end
    {p11[y[1:0]], k10[y[0:0]][1]} = {f((x), y), 8'd117};
    b12 <= (z[2] ? (e + 8'd244) : p11[12:12]);
    begin : B1_21 b12 <= b00; for (int i10 = 0; i10 < 4; i10++) begin p11[x[2:0] +: 2] = k10[i10][2]; if (x[1:0] == y[1:0]) begin b12 <= e; end else begin k10[i10][2][1] = (k10[1'(y + i10)][y[1:0]] & f((e), x)); end if (x[i10]) begin b12 <= z; p11[z[2:0] +: 3] <= f((x[3:0]), x); k10[i10][i10][2:1] = p11[2 +: 4]; b12 = e; end end k10[1][x[1:0]][1:0] <= (k10[z[0:0]][2'(y + 1)][2'(z + 1) -: 2] | y); end
    b12 <= e;
  end
  assign o = {16'(b00), 16'(w01), 16'(k10[0][0]), 16'(k10[0][1]), 16'(k10[0][2]), 16'(k10[1][0]), 16'(k10[1][1]), 16'(k10[1][2]), 16'(p11), 16'(b12)};
endmodule
