//# div_reg
module t(input clk, input signed [7:0] a, output logic [15:0] o); function automatic [7:0] sat(input signed [8:0] v); return v[8] != v[7] ? {v[8], {7{~v[8]}}} : 8'(v); endfunction localparam [7:0] M = sat(9'sd300 >>> 1); always_ff @(posedge clk) o <= {M, sat(a + 9'(o[7:0]))}; endmodule
