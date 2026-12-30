// posit/log or int4 packed MAC: 128 x int4 with zero point, grouped, plus 2:4 sparsity mux; block floating exponent max; nested functions with structs
module r04 #(parameter int N = 128) (input logic clk, input logic [N-1:0][3:0] a, w, input logic [N/4-1:0][5:0] sp, input logic signed [3:0] za, input logic sp_en, input logic [N/8-1:0][4:0] ex, output logic signed [23:0] y, output logic [4:0] em);
  localparam int G = N / 8; logic signed [4:0] aa [N]; logic signed [11:0] g [G]; logic signed [23:0] s;
  function automatic logic [1:0] pos(input logic [5:0] c, input logic k); case (c) 6'd0: return k ? 2'd1 : 2'd0; 6'd1: return k ? 2'd2 : 2'd0; 6'd2: return k ? 2'd3 : 2'd0; 6'd3: return k ? 2'd2 : 2'd1; 6'd4: return k ? 2'd3 : 2'd1; default: return k ? 2'd3 : 2'd2; endcase endfunction
  always_comb begin for (int i = 0; i < N; i++) begin automatic int j = i; if (sp_en) j = (i / 4) * 4 + int'(pos(sp[i/4], i[0])); aa[i] = $signed(a[j]) - 5'(za); end
    em = '0; for (int i = 0; i < G; i++) if (ex[i] > em) em = ex[i];
    s = '0; for (int i = 0; i < G; i++) begin g[i] = '0; for (int k = 0; k < 8; k++) if (!sp_en || k[1] == 0) g[i] += 12'(aa[8*i+k] * $signed(w[8*i+k])); s += 24'($signed({g[i], 11'b0}) >>> (em - ex[i])); end end
  always_ff @(posedge clk) y <= s;
endmodule
