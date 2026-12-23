// generate for: solo una copia non legge niente
module al3(input clk, input [1:0] a, output reg [1:0] q);
  reg [1:0] y; genvar i;
  generate for (i=0;i<2;i=i+1) begin: g
    always @(*) if (i==0) y[i] = 1'b1; else y[i] = a[i];
  end endgenerate
  always @(posedge clk) q <= y;
endmodule
