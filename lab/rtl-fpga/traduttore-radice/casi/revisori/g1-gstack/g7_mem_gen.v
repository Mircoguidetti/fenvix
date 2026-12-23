module q(input clk, input we, input [3:0] a, input [7:0] x, output [15:0] o0);
  genvar i;
  generate for (i = 0; i < 2; i = i + 1) begin : f
    reg [7:0] m [0:15];
    always @(posedge clk) if (we) m[a] <= x + i;
    assign o0[8*i +: 8] = m[a];
  end endgenerate
endmodule
