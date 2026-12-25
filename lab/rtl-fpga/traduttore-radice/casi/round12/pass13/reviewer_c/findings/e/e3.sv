module e3(input clk, input rst, input [7:0] a, output logic [7:0] y, output logic [7:0] c, output logic [7:0] k);
  wire [7:0] nx = c + 1;
  always @(posedge clk) begin c = nx; k <= c; end
  always @(posedge clk) if (rst) y <= 0; else y <= nx;
endmodule
