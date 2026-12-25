// first one that is set, and what goes with it: the variable has no value when nothing is set, and nobody reads it then
module r9(input clk, input [3:0] req, input [3:0][7:0] d, output logic [7:0] y, output logic v);
  function automatic logic [7:0] first(input [3:0] r, input [3:0][7:0] x);
    logic [7:0] u;
    for (int i = 0; i < 4; i++) if (r[i]) begin u = x[i]; break; end
    return |r ? u : 8'd0;
  endfunction
  assign y = first(req, d); assign v = |req;
endmodule
