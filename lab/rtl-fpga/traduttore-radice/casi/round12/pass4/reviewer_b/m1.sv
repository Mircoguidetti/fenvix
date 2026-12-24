module m1(input clk, input [3:0][7:0] d, output logic [3:0][7:0] o, output [31:0] o2);
  logic [7:0] p [4]; for (genvar g=0;g<4;g++) begin: b always @(posedge clk) p[g] = d[g] ^ 8'(g); end
  assign o2 = {p[3],p[2],p[1],p[0]};
  always @(posedge clk) o <= d;
endmodule
