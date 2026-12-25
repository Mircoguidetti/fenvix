module pd(input clk, input [30:0] d, output logic [4:0][30:0] r0, r1, r2, output logic [161:0] pw, output logic [3:0][2:0][1:0] q, q2);
  typedef logic [4:0][30:0] row_t; typedef row_t [2:0] rows_t; typedef struct packed { row_t r; logic [6:0] b; } prow_t;
  rows_t rows; prow_t prow;
  always_comb begin rows = '{default: 4}; prow = '{r: '{default: d}, b: 7'd5}; {r2, r1, r0} = rows; pw = prow; q = '{default: d[1:0]}; q2 = '{0: '{default: 2'd1}, default: 2}; end
endmodule
