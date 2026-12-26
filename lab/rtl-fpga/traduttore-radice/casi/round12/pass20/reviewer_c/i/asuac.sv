module t_asuac(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) assume (ok); // seen
    else n <= n + 1;
endmodule
