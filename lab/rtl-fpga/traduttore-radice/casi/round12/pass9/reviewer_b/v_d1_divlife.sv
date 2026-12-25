module t(input clk, input signed [3:0] i, output logic signed [31:0] q, output logic signed [31:0] p, output logic signed [63:0] u);
  always_comb begin int a, b; a = 32'sh80000000; b = -1; a = a / b; q = a ^ i; end
  always_comb begin int a; p = 0; for (int k = -2; k < 1; k++) begin a = 32'sh80000000 / k; p = p + a; end p = p + i; end
  function automatic logic signed [63:0] f(logic signed [63:0] x, y); return x / y; endfunction
  assign u = f(64'sh8000000000000000, -64'sd1) + i;
endmodule
