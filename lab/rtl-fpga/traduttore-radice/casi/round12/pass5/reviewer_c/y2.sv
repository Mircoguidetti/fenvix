module y2(input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x, input int n);
    logic [7:0] t; 
    if (n == 0) f = x;
    else begin for (int i = 0; i < 8; i++) t[i] = x[7 - i] ^ n[0]; f = f(t, n - 1) + t; end
  endfunction
  always_comb y = f(a, 3);
endmodule
