module d3(input logic clk, input logic [7:0] x [100], input logic [6:0] b, output logic [7:0] q);
  logic [7:0] p [100]; assign p[0] = x[0]; for (genvar i=1;i<100;i++) assign p[i] = p[i-1] ^ x[i]; assign q = p[b];
endmodule
