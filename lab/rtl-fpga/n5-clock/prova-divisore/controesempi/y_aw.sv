module q(input clk, input e, output [3:0] o9, output [3:0] o0, output [3:0] o1);
  reg [3:0] m [0:1];
  always @(posedge clk) if (e) m <= '{4'd5, 4'd6};
  assign o0 = m[0]; assign o1 = m[1];
  reg [3:0] k = 4'd0; always @(posedge clk) k <= k + 4'd1;
  assign o9 = k;
endmodule
