module g6(input clk, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m) a[3:0] <= a[3:0] + d[3:0];
  always @(negedge m) begin a[7:4] <= d[7:4]; b <= b + a[7:4]; end
endmodule
