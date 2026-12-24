//clk M4b clk=2
module M4b(input clk, input [7:0] d, output [7:0] q);
  logic [7:0] p [0:3]; assign p[0] = d;
  for (genvar i=0;i<3;i++) always_ff @(posedge clk) p[i+1] <= p[i] + 8'd1;
  assign q = p[3];
endmodule
