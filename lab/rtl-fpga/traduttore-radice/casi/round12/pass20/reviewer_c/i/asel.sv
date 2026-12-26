module t_asel(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en)
      assert (ok);
    // count the idle cycles
    else
      n <= n + 1;
  end
endmodule
