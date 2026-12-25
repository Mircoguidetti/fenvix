package pk; typedef struct packed { logic [2:0] a; struct packed { logic v; logic [4:0] d; } in; } t_t; typedef union packed { t_t s; logic [8:0] raw; logic [2:0][2:0] tri3; } u_t; endpackage
module st_nested(input clk, input [8:0] r, input [1:0] k, output pk::u_t q, output [2:0] o);
  pk::u_t u;
  always_ff @(posedge clk) begin u.raw <= r; u.s.in.d[k] <= r[0]; q <= u; q.tri3[k == 3 ? 0 : k] <= u.s.a; end
  assign o = u.tri3[1] ^ u.s.in.d[2:0];
endmodule
