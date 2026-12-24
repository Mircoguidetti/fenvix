module q4(input clk, input [7:0] a, input e, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] v;
  always @(posedge clk) begin v[1:0] = a[1:0]; v[0] = v[0] ^ e; end
  always @(posedge clk or posedge v[0]) if (v[0]) v[7:4] = 5; else v[7:4] = v[7:4] + 1;
  always @(posedge v[1]) y <= y + v;
  assign z = v;
endmodule
