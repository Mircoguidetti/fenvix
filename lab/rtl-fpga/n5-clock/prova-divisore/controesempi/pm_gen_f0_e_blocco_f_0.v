module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  for (genvar i = 0; i < 1; i = i + 1) begin : f
    reg [3:0] k;
    always @(posedge clka) if (we) k <= 4'd6;
  end
  if (1) begin : f_0
    reg [3:0] k = 4'd0;
    always @(posedge clka) k <= a[3:0];
  end
  assign o0 = {f_0.k, f[0].k};
  assign o1 = a;
endmodule
