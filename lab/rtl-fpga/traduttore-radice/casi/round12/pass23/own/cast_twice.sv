module t(input signed [15:0] a, input s, output logic [15:0] o); 
function automatic logic [15:0] pick(input logic signed [15:0] v, input k); return k ? 16'(v >>> 2) : 16'h1234; endfunction 
localparam [15:0] R = pick(16'sd64, 1'b1); always_comb o = pick(a, s) + R; endmodule
