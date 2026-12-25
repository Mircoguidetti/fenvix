module f_static_init(input clk, input d, output logic [7:0] o);
  function automatic [7:0] cnt(input x); static int n = 5; if (x) n = n + 1; return 8'(n); endfunction
  always_ff @(posedge clk) o <= cnt(d);
endmodule
