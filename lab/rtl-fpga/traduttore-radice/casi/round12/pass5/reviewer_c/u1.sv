module u1(input clk, input [3:0] x, z, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] t [0:3];
  always_ff @(posedge clk) begin : top
    t[0] <= a;
    begin : in1
      if (x[0]) begin t[1] <= b; disable in1; end
      t[0] <= b; t[1] <= a;
      if (x[1]) begin t[0] <= ~a; disable top; end
      t[z[1:0]] <= a + b;
      if (z[2]) disable in1;
      t[1][3:0] <= b[7:4];
    end
    if (z[3]) t[0][7:6] <= b[1:0];
    t[3] <= t[0];
  end
  assign y = t[0] ^ t[1] ^ {t[2][3:0], t[3][3:0]};
endmodule
