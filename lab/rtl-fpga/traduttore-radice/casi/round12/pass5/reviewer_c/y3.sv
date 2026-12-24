module y3(input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x, input int n);
    logic [7:0] t; 
    if (n == 0) return x;
    t[3:0] = x[7:4];
    if (^t[3:0]) t[7:4] = x[3:0]; else t[7:4] = ~x[3:0];
    return f(t, n - 1) ^ {t[0], t[7:1]};
  endfunction
  always_comb y = f(a, 3);
endmodule
