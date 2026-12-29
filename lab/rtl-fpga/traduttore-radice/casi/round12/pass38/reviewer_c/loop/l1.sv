module l1(input logic clk, input logic [7:0] x [8], input logic [2:0] b, output logic [7:0] q, output logic [7:0] r);
  logic [7:0] p [8]; assign p[0] = x[0]; for (genvar i=1;i<8;i++) assign p[i] = p[i-1] > x[i] ? p[i-1] : x[i]; assign q = p[b]; always_ff @(posedge clk) r <= p[7];
endmodule
