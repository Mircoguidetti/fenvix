module t(input clk, input [31:0] a, output logic [127:0] y); logic [64:0] s; always_comb s = {33'h1_ffff_ffff, a}; always_ff @(posedge clk) y <= 128'(s); endmodule
