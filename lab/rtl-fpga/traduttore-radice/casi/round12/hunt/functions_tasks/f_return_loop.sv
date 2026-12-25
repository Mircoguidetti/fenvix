module f_return_loop(input clk, input [7:0] d, input [2:0] s, output [3:0] o);
  function automatic [3:0] first(input [7:0] x, input [2:0] st); for (int i = 0; i < 8; i++) if (i >= int'(st) && x[i]) return 4'(i); return 4'd15; endfunction
  assign o = first(d, s);
endmodule
