module mask(input logic clk, input logic [4:0] x, input logic a, input logic [1:0] d, output logic [39:0] p, output logic [3:0] o);
  reg [3:0] n = 4'd9;
  always @(posedge clk) p <= 4'd2 ** {1'b1, x};
  always @(posedge clk) if (a) n[1:0] <= d;
  always @(posedge clk) o <= n;
endmodule
