module a3 (input clk, input [1:0] op, input [3:0] a, output logic [3:0] y);
  function automatic [3:0] f(input [1:0] o, input [3:0] v);
    logic [3:0] s; int j;
    s = 4'd0;
    for (int i = 0; i < 4; i++) begin
      j = 0;
      case (o)
        2'd1: begin j = i + 1; s[j] = v[i]; end
        2'd2: s[i] = v[i];
        default: s[i] = ~v[i];
      endcase
    end
    return s;
  endfunction
  always_ff @(posedge clk) y <= f(op, a);
endmodule
