module t_aslab(input clk, input en, ok, output logic [7:0] n = 0); 
  always @(posedge clk) begin
    if (en) chk: assert (ok) /* c */ ;
    else n <= n + 1;
  end
endmodule
