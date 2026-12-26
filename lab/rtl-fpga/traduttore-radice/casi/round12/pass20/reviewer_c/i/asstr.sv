module t_asstr(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) assert (ok);  /* x */  else n <= n + 1;
endmodule
