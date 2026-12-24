module t2(input clk, input [7:0] d, input [2:0] n, output logic [4:0] q);
  function automatic logic prev(input int i); return i == 0 ? d[0] : q[i-1]; endfunction
  always_ff @(posedge clk)
    for (int i = 0; i < 5 && i <= n; i++) q[i] <= prev(i);
endmodule
