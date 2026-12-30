module g_fld_fn(input clk, input [3:0] a, output logic [7:0] z);
 function automatic [7:0] f(input [3:0] a); struct packed {logic [2:0] h; logic [3:0] f; logic l;} s;
 s = '0; for (int i = 0; i < 4; i++) if (i < 2) s.f[i + 1] = a[i]; else s.f[i + 1] = ~a[i];
 return s; endfunction
 assign z = f(a); endmodule
