module t(input clk, input go, input [7:0] d, output logic [7:0] q, output logic [7:0] c, output logic [7:0] o);
  function static [7:0] acc(input [7:0] x); static logic [7:0] tot = 5; tot = tot + x; acc = tot; endfunction
  function static [7:0] fil(input en, input [7:0] x); if (en) fil = x; endfunction
  logic [7:0] n = 0;
  always_ff @(posedge clk) begin static int k = 3; if (go) begin q <= acc(d); k = k + 1; end n <= n + 8'(k); c <= fil(go, d ^ n); end
  assign o = n;
endmodule
