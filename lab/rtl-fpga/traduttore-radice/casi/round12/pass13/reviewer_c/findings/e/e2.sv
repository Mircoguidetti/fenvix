module e2(input clk, input rst, input [7:0] a, output logic [7:0] y, output logic [7:0] c);
  wire [7:0] nx = c + 1; wire [7:0] s = c ^ a;
  always @(posedge clk) if (rst) begin c = 0; y = 0; end else begin y = s; if (a[0]) c = nx; end
endmodule
