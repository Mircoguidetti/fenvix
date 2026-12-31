module t(input clk, input [7:0] a, b, input [1:0] s, output logic [7:0] y, z);
 function automatic logic [7:0] f(input [7:0] a, b, input [1:0] s); case (s) 0: return a; 1: begin if (s[0]) return b; return a ^ b; end default: if (s == 2) return a + b; else if (s == 3) return a - b; endcase return 8'hee; endfunction
 always_comb begin z = a; if (s != 0) begin for (int i=0;i<4;i++) begin if (s == 0) break; z = z + b; if (i == s) break; end end else z = b; end
 assign y = f(a,b,s);
endmodule
