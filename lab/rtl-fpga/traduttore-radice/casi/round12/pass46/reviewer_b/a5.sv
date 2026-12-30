module a5 (input clk, input [1:0] op, input [3:0] a, output logic [3:0] y);
  function automatic [3:0] f(input [1:0] o, input [3:0] v);
    logic [3:0] s;
    static int k = 0;
    s = 4'd0;
    for (int i = 0; i < 2; i++) begin s[k] = v[i]; k = k + 1; end
    return s;
  endfunction
  always_ff @(posedge clk) y <= f(op, a);
endmodule
