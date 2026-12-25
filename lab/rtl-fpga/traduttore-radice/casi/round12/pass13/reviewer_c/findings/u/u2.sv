module u2(input clk, input [7:0] a, input c, output logic [7:0] q, r, s);
  integer i; logic [7:0] t;
  always @* begin q = 0; if (c) for (i=0;i<8;i=i+1) q[i] = a[7-i]; end
  always @* begin r = a; if (!c) begin for (i=0;i<4;i=i+1) r[i] = 0; end end
  always @(posedge clk) begin for (i=0;i<8;i=i+1) if (a[i]) s[i] <= ~s[i]; end
endmodule
