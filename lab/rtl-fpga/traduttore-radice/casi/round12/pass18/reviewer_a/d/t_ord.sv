module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_ord(input clk, input [31:0] a, output ok);
  logic [7:0] p [0:3], q [0:3]; assign p[0]=a[7:0], p[1]=a[15:8], p[2]=a[23:16], p[3]=a[31:24];
  sx u(.x(p), .y(q)); assign ok = q[0] == 8'(p[0]+3) && q[1] == 8'(p[1]+2) && q[2] == 8'(p[2]+1) && q[3] == p[3];
endmodule
