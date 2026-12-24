module o1(input ca, cb, input [7:0] d, input rn, output logic [7:0] q, r);
  // divided clock, blocking divider, data crossing
  logic dv; logic [7:0] s; wire [7:0] n = s + 1;
  always @(posedge ca or negedge rn) if (!rn) dv = 0; else dv = ~dv;
  always @(posedge dv) begin s = d; q <= n; end
  always @(posedge cb) r <= q ^ n;
endmodule
