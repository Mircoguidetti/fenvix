module a4(input clk, rst, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m or posedge rst) if (rst) a <= 0; else a <= a + d;
  always @(negedge m or posedge rst) if (rst) b <= 0; else b <= a;
endmodule
