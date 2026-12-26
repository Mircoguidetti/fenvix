module t_aselif(input clk, input en, ok, m, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) a1: assert (n < 200); // never more
    else if (m) n <= n + 1;
endmodule
