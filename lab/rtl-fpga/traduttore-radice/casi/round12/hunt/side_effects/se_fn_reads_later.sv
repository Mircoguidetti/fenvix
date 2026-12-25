module se_fn_reads_later(input clk, input [7:0] a, b, output logic [7:0] q, r);
  function automatic [7:0] f(); return a ^ r; endfunction
  always_comb q = f();
  always_comb r = b + 1;
endmodule
