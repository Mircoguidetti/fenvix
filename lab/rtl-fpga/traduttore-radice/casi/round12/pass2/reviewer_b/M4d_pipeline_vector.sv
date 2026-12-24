//clk M4d clk=2
module M4d(input clk, input d, output q);
  logic [3:0] p; assign p[0] = d;
  for (genvar i=0;i<3;i++) always_ff @(posedge clk) p[i+1] <= ~p[i];
  assign q = p[3];
endmodule
