module t_asser(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en) assert (ok); /* synthesis translate_on */
    else n <= n + 1;
  end
endmodule
