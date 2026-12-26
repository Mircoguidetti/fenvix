module t_aspar(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) assert (ok || ")" == 8'h20);
    else n <= n + 1;
endmodule
