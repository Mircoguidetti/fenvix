module shint(input logic clk, input logic [31:0] a, input logic [31:0] n, output logic [31:0] y, output logic [31:0] z);
  always_ff @(posedge clk) y <= a << n;
  assign z = a >> n;
endmodule
