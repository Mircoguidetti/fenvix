module q4(input [1:0] i, input [7:0] a, input s, output logic [7:0] y);
  logic [3:0][1:0] t;
  always_comb begin
    for (int k = 0; k < 4; k++) begin if (k == i) t[k] = a[1:0]; else t[k] = k == 0 ? a[3:2] : t[k-1]; end
    if (s) t[i] = t[0] ^ 2'd1;
    y = t;
  end
endmodule
