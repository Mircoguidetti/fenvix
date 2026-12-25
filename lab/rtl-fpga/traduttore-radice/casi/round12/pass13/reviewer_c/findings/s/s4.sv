module s4(input clk, input [3:0] a, b, output logic [3:0] y, z);
  logic [3:0] v [2]; assign v[0] = a; assign v[1] = b;
  always @(v[0]) y = v[0] + v[1]; 
  always @(a[1:0], b) z = z + a;
endmodule
