module a1(input clk, input we, input [7:0] wa, input [159:0] d, input [2:0] l, output logic [15:0] y, z);
 logic [9:0][15:0] m [256];
 always_ff @(posedge clk) begin
  if (we) m[wa] = d;
  m[3][2] = m[3][1] + d[15:0];
  if (d[0]) m[wa][l%10] = 16'h1234;
  y <= m[3][2]; z <= m[3][1] ^ m[4][0];
 end
endmodule
