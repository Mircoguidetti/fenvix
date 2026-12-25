module st_pattern(input clk, input [3:0] a, input c, output logic [10:0] o, p, output logic [10:0] r);
  typedef struct packed { logic [3:0] fx; logic signed [3:0] fy; logic [2:0] fz; } t;
  t s; localparam t K = '{fx: 4'd9, default: '1};
  always_comb begin if (c) s = '{fx: a, fy: -a, fz: 3'(a)}; else s = '{default: '0}; o = s; p = K; p[1:0] = a[1:0]; end
  always_ff @(posedge clk) r <= '{fy: s.fy >>> 1, fx: s.fx, fz: s.fy < 0 ? 3'd1 : 3'd2};
endmodule
