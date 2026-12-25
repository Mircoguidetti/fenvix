module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic v = 1; always_comb v = en; function automatic logic g(input logic x); return !x; endfunction always_ff @(posedge clk iff !v) o <= o + 1; always @(v) o2 = {8{v}};
endmodule
