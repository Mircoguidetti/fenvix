module m2(input clk, input [7:0] a, output logic [7:0] q);
  wire [7:0] base = 8'd16; wire [7:0] top = base + 8'd4; logic [7:0] q0; logic [7:0] m [4];
  initial begin q0 = top; for (int i=0;i<4;i++) m[i] = top + i[7:0]; end
  always_ff @(posedge clk) begin q <= m[a[1:0]] ^ q0; end
endmodule
