module t(input clk, input [1:0] k, input [31:0] d, input en, output logic [31:0] q, output logic [31:0] q2); logic [95:0] m[4];  function automatic logic [1:0] f(input logic [1:0] i); return m[i][65:64]; endfunction
 always_ff @(posedge clk) begin m[f(k)] <= {d, ~d, d ^ 32'h5}; end assign q = m[k][31:0] ^ m[~k][95:64], q2 = m[d[1:0]][63:32]; endmodule
