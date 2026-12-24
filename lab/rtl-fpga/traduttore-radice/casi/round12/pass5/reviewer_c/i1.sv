module i1(input en, input [7:0] a, input [3:0] c, output logic [7:0] y, output logic [3:0] z);
  function automatic [3:0] first(input [7:0] x); for (int q = 0; q < 8; q++) if (x[q]) return q[3:0]; return 4'd8; endfunction
  always_comb begin y = 0; if (en) y = first(a) + c; end
  always_comb if (en && c[0]) z = first(a ^ {c, c}); else z = first(a);
endmodule
