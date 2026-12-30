// packed arrays going up, structs in unions, writes of fields at places that change, lvalue concatenations
module e03 (input logic clk, input logic [0:15] a, input logic [3:0] i, j, input logic [7:0] d, output logic [0:3][0:7] m, output logic [63:0] r, output logic [7:0] x, y, output logic co);
  typedef struct packed {logic [0:3][3:0] n; logic [15:0] h;} s_t; typedef union packed {s_t s; logic [3:0][7:0] b; logic [31:0] w;} u_t; u_t [1:0] q;
  always_ff @(posedge clk) begin q[i[3]].s.n[i[1:0]] <= d[3:0]; q[~i[3]].b[j[1:0]][5 -: 3] <= d[7:5]; if (j == 9) q[0].w <= {a, a}; if (d == 8'h7f) q <= '0;
    m[i[1:0]][j[2:0]] <= a[i]; m[j[3:2]][2:4] <= d[2:0]; end
  assign r = q; always_comb {co, x[3:0], y[7:4]} = {1'b0, a[4:11]} + 9'(d); assign {x[7:4], y[3:0]} = {<<4{d}};
endmodule
