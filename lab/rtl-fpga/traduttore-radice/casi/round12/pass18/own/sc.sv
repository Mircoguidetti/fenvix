module sc(input clk, input [2:0] i, output logic [2:0] s, output logic h, output logic [2:0] s2, output logic h2);
  function [2:0] mut(input [2:0] k); s = k; mut = 0; endfunction
  function [2:0] mut2(input [2:0] k); s2 = k; mut2 = 0; endfunction
  always @(posedge clk) begin
    s = i;
    case (s + 3'd1)
      mut(2): h = 1;
      3: h = 1;
      default: h = 0;
    endcase
    s2 = i;
    case (s2) mut2(2), 2: h2 = 1; default: h2 = 0; endcase
  end
endmodule
