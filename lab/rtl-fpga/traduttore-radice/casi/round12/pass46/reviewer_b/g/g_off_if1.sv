module g_off_if1(input clk, input [3:0] a, output logic [7:0] z);
 function automatic [7:0] f(input [3:0] a); logic [4:1] s;
 s = '0; for (int i = 0; i < 4; i++) if (i < 2) begin s[i + 2] = a[i]; end else begin if (a[0]) s[i + 2] = ~a[i]; end
 return s; endfunction
 assign z = f(a); endmodule
