module t_covac(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) cover (ok); // seen
    else n <= n + 1;
endmodule
