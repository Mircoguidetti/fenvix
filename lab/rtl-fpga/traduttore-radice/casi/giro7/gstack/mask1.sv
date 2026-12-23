module mask1(input logic clk, input logic a, input logic [1:0] d, output logic [3:0] o);
  reg [3:0] n = 4'd9;
  always @(posedge clk) if (a) n[1:0] <= d;
  always @(posedge clk) o <= n;
endmodule
