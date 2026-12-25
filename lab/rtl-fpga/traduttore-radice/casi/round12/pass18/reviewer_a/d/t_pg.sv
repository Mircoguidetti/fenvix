module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_pg(input clk, input [7:0] a, output logic ok);
  parameter int T [4] = '{3, 5, 7, 9}; localparam logic [3:0][7:0] R = {8'd9, 8'd7, 8'd5, 8'd3}; assign ok = T[a[1:0]] == R[a[1:0]];
endmodule
