module g5(input clk, input [7:0] d, output logic [7:0] b, output logic [7:0] o);
  logic dv, x; logic [7:0] mem [0:15];
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m) mem[d[3:0]] <= d;
  always @(negedge m) b <= mem[d[3:0]];
  assign o = mem[d[7:4]];
endmodule
