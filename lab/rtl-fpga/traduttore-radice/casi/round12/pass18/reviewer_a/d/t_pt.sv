module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_pt(input clk, input [15:0] a, output logic ok);
  function automatic logic [15:0] sw(input logic [1:0][7:0] x); sw = {x[0], x[1]}; endfunction
  typedef struct packed {logic [3:0] a; logic [1:0][2:0] b; logic [5:0] c;} S; S s; assign s = S'(sw(a)); logic [15:0] r; assign r = {a[7:0], a[15:8]};
  S t; always_comb begin t = s; t.b[1][2:1] = 2'b10; t.b[0] += 3'd1; t.c[3 -: 2] = ~t.c[3 -: 2]; end assign ok = t == {r[15:12], 2'b10, r[9], r[8:6] + 3'd1, r[5:4], ~r[3:2], r[1:0]};
endmodule
