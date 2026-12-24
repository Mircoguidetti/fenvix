module p3(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [4:0] r);
  wire [4:0] w = q ^ 5'h3;
  function automatic logic g(input int i); return w[i]; endfunction
  always_ff @(posedge clk) begin repeat (k) begin q[0] <= d[0]; q[1] <= g(0); r[k] <= q[k]; end end
endmodule
