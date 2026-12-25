module t(input clk, input [7:0] d, input [4:0] a, output logic [7:0] m[16]); function automatic [4:0] f(input [4:0] x); f = x + 3; endfunction always_ff @(posedge clk) m[f(a)] <= d; endmodule
