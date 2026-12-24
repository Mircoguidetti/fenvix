module k1(input [3:0] a, input s, output logic [7:0] y, output logic q);
  logic [7:0] t;
  always_comb begin
    q = 0;
    for (int i = 0; i < 4; i++) begin
      t[i] = a[i]; if (s) q = q ^ t[i];
    end
    t[7:4] = ~t[3:0]; y = t;
  end
endmodule
