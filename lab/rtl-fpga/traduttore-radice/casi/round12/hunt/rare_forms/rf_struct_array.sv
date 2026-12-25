module rf_struct_array(input clk, input [11:0] a, input [1:0] i, output logic [11:0] q, output logic [3:0] r);
  typedef struct packed {logic [3:0] x; logic [1:0][3:0] y;} p_t; p_t [3:0] v; p_t m [0:3];
  always_ff @(posedge clk) begin v[i] <= a; v[~i].y[0] <= a[3:0]; m[i].x <= a[7:4]; m[i].y[i[0]] <= a[11:8]; end assign q = v[0] ^ m[2]; assign r = v[i].y[i[1]] + m[i].x;
endmodule
