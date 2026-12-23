module q(input clk, input [3:0] x, output [15:0] o0);
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : f
    reg [3:0] k; wire [3:0] d;
    if (i == 0) assign d = x; else assign d = f[i-1].k;
    always @(posedge clk) k <= d + i;
    assign o0[4*i +: 4] = k;
  end endgenerate
endmodule
