module f_noinline_static(input clk, input [7:0] a, output logic [7:0] o);
  function automatic [7:0] upd(input [7:0] x); /*verilator no_inline_task*/ reg [7:0] t; begin t = 3; if (x[0]) t = x; for (int i = 0; i < 3; i++) if (x[i]) t = t - {5'b0, x[2:0]}; upd = t + 1; end endfunction
  always_ff @(posedge clk) o <= upd(a) ^ upd(o);
endmodule
