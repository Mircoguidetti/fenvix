module q2(input [7:0] a, input s, output logic [7:0] y, output logic [3:0] z);
  logic [7:0] t;
  function automatic [3:0] hi(input [7:0] v); hi = v[7:4]; endfunction
  always_comb begin
    t[3:0] = a[3:0]; z = hi(t);
    t[7:4] = a[7:4] + {3'b0, s}; y = t;
  end
endmodule
