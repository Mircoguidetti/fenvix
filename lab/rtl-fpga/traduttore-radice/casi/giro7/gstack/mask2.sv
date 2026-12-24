module mask2(input logic clk, input logic [7:0] s, input logic [127:0] v, input logic a, input logic [1:0] d, output logic [69:0] p, output logic [3:0] o);
  reg [3:0] n = 4'd9;
  always @(posedge clk) p <= v[s[6:0] -: 70];
  always @(posedge clk) if (a) n[1:0] <= d;
  always @(posedge clk) o <= n;
endmodule
