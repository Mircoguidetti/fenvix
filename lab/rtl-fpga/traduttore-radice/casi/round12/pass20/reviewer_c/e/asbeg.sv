module t_asbeg(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en) begin assert (ok); end
    else n <= n + 1;
  end
endmodule
