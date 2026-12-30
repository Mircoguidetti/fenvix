module g_arr1_fn(input clk, input [3:0] a, output logic [7:0] z);
 function automatic [7:0] f(input [3:0] a); logic s [1:4];
 foreach (s[q]) s[q] = 0; for (int i = 0; i < 4; i++) if (i < 2) s[i + 2] = a[i]; else s[i + 2] = ~a[i];
 return {s[1], s[2], s[3], s[4]}; endfunction
 assign z = f(a); endmodule
