module a4 (input clk, input [1:0] op, input [3:0] a, output logic [3:0] y);
  function automatic [3:0] f(input [1:0] o, input [3:0] v);
    logic [3:0] s;
    s = 4'd0;
    for (int i = 0; i < 4; i++)
      case (o)
        2'd1: for (int j = i; j < 5; j++) s[j] = v[i];
        default: s[i] = ~v[i];
      endcase
    return s;
  endfunction
  always_ff @(posedge clk) y <= f(op, a);
endmodule
