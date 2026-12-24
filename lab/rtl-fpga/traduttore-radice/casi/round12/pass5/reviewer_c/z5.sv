module z5(input clk, input [7:0] d, output logic [15:0] o);
  logic [15:0] v;
  task inc(inout [7:0] x); x = x + d; endtask
  always @(posedge clk) inc(v[7:0]);
  always @(posedge clk) inc(v[15:8]);
  assign o = v;
endmodule
