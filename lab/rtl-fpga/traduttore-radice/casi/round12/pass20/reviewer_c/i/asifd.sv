`ifdef NOPE
`else
module t_asifd(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk)
    if (en) assert (ok);
`ifndef FOO
    else n <= n + 1;
`endif
endmodule
`endif
