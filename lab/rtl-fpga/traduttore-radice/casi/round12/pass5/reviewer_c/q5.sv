module q5(input [1:0] i, input [7:0] a, input s, output logic [7:0] y);
  logic [7:0] t;
  always_comb begin
    t[i*2 +: 2] = a[1:0]; t[i*2+4 & 6 +: 2] = a[3:2];
    y = 0; y[i] = t[i*2]; 
  end
endmodule
