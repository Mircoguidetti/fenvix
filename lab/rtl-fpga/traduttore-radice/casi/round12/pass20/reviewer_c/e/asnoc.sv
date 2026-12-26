module t_asnoc(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en) assert (ok);
    else n <= n + 1;
  end
endmodule
