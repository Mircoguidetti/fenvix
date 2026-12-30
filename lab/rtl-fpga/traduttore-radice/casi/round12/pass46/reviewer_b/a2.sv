module a2 (input clk, input [7:0] m, input [3:0] a, output logic [3:0] y);
  function automatic [3:0] f(input [7:0] m, input [3:0] v);
    logic [3:0] s; int k;
    s = 4'd0; k = 0;
    for (int i = 0; i < 4; i++) begin
      if (m[k++]) s[k] = v[i];
    end
    return s;
  endfunction
  always_ff @(posedge clk) y <= f(m, a);
endmodule
