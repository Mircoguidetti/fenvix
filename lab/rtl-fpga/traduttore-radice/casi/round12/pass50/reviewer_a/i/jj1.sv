module t(input clk, input [7:0] a, b, input e, output logic [7:0] y, z);
 function automatic logic [7:0] f(input [7:0] a, b); logic [7:0] r; r = a; if (a > b) begin r = r + 1; if (a > b) return r; r = b; end else r = r ^ 8'h55; r = r + 3; return r; endfunction
 function automatic logic [7:0] g(input [7:0] a, b, input e); logic [7:0] r; r = a; if (e && a > b) begin if (a > b) begin r = ~r; return r; end r = 0; end r = r + 3; return r; endfunction
 assign y = f(a,b), z = g(a,b,e);
endmodule
