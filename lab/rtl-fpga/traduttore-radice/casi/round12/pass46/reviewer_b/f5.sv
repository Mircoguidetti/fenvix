module f5 (input clk, input [3:0] a, output logic [3:0] z);
  function automatic [3:0] f(input [3:0] v);
    logic [3:0] s;
    s = 4'd0;
    for (int i = 0; i < 4; i++)
      if (i < 2) s[i + 1] = v[i];
      else       s[i + 1] = ~v[i];
    return s;
  endfunction
  always_ff @(posedge clk) z <= f(a);
endmodule
