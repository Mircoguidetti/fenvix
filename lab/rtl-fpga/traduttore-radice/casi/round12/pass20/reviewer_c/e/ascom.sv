module t_ascom(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en) assert (ok);   // must hold when enabled
    else n <= n + 1;
  end
endmodule
