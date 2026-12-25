module t_ci(output logic [31:0] y, output [15:0] z, output bad); // position i: s = i - 8
 function automatic logic [1:0] f(input logic signed [3:0] s); case (s) inside [-8:-3]: return 1; [-2:2], 5: return 2; default: return 3; endcase endfunction
 function automatic logic h(input logic signed [3:0] s); return s inside {[-2:2]}; endfunction
 function automatic logic k(input logic signed [3:0] s); case (s) inside [-2:2]: return 1; default: return 0; endcase endfunction
 logic [15:0] c; always_comb for (int i = 0; i < 16; i++) begin y[2*i +: 2] = f(4'(i - 8)); z[i] = h(4'(i - 8)); c[i] = k(4'(i-8)); end assign bad = z != c; endmodule
