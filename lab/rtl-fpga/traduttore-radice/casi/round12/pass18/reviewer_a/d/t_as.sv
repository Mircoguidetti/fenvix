module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_as(input clk, input [15:0] a, output logic ok);
  logic [7:0] x, y; logic c; always_comb begin {c, x} = a[7:0] + a[15:8]; {y[3:0], y[7:4]} = a[7:0]; end wire [8:0] z = {1'b0, a[7:0]} + {1'b0, a[15:8]}; assign ok = {c, x} == z && y == {a[3:0], a[7:4]};
endmodule
